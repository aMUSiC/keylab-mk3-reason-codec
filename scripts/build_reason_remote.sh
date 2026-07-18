#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
DEVICES_ROOT="${WORKSPACE_ROOT}/src/devices"

ensure_dir() { mkdir -p "$1"; }

write_text_file() {
  local path="$1"
  python3 -c '
import sys, pathlib
path = pathlib.Path(sys.argv[1])
content = sys.stdin.read()
path.parent.mkdir(parents=True, exist_ok=True)
path.write_text(content, encoding="utf-8", newline="")
' "$path"
}

get_device_fragments() {
  local root="$1"
  local ext="$2"
  if [[ -d "$root" ]]; then
    find "$root" -type f -name "*.${ext}" | LC_ALL=C sort
  fi
}

replace_marker_block() {
  local file_path="$1"
  local begin_marker="$2"
  local end_marker="$3"
  local replacement="$4"
  python3 - "$file_path" "$begin_marker" "$end_marker" "$replacement" <<'PY'
import sys, pathlib, re
path = pathlib.Path(sys.argv[1])
begin = sys.argv[2]
end = sys.argv[3]
replacement = pathlib.Path(sys.argv[4]).read_text(encoding="utf-8") if sys.argv[4] else ""
text = path.read_text(encoding="utf-8")
pattern = re.compile(r'(' + re.escape(begin) + r'\s*\r?\n)(.*?)(' + re.escape(end) + r')', re.S)
new_text, count = pattern.subn(lambda m: m.group(1) + (replacement + "\r\n" if replacement else "") + m.group(3), text)
if count == 0:
    raise SystemExit(f"Could not find marker block {begin} ... {end} in {path}")
path.write_text(new_text, encoding="utf-8", newline="")
PY
}

build_one_codec() {
  local source_root_relative="$1"
  local output_file_relative="$2"
  local map_template_relative="$3"
  local output_map_relative="$4"
  local is_midi="$5"

  local source_root="${WORKSPACE_ROOT}/${source_root_relative#./}"
  local output_file="${WORKSPACE_ROOT}/${output_file_relative#./}"
  local dist_codec_dir
  dist_codec_dir="$(dirname "$output_file")"
  local dist_maps_dir="${WORKSPACE_ROOT}/dist/Remote/Maps/Arturia"

  ensure_dir "$dist_codec_dir"
  ensure_dir "$dist_maps_dir"

  local parts=()
  if [[ "$is_midi" == "true" ]]; then
    parts=("00M_Header.lua" "10M_State.lua" "20M_ItemsAndInputs.lua" "30M_DefaultsAndMappings.lua" "40M_Utils.lua" "50M_MidiBuilders.lua" "60M_OutputLogic.lua" "70M_RemoteCallbacks.lua")
  else
    parts=("00_Header.lua" "10_State.lua" "11_Icons.lua" "12_Colors.lua" "13_Leds.lua" "19_ConfigAndConstants.lua" "20_ItemsAndInputs.lua" "30_DefaultsAndMappings.lua" "40_Utils.lua" "50_MidiBuilders.lua" "60_OutputLogic.lua" "70_RemoteCallbacks.lua")
  fi

  local tmp_dir
  tmp_dir="$(mktemp -d)"
  trap 'rm -rf "$tmp_dir"' RETURN

  local labels_file="${tmp_dir}/device_labels.txt"
  : > "$labels_file"
  if [[ "$is_midi" == "false" ]]; then
    while IFS= read -r file; do
      [[ -s "$labels_file" ]] && printf '\r\n\r\n' >> "$labels_file"
      python3 - "$file" >> "$labels_file" <<'PY'
from pathlib import Path
import sys
print(Path(sys.argv[1]).read_text(encoding="utf-8").strip(), end="")
PY
    done < <(get_device_fragments "$DEVICES_ROOT" "lua")
  fi

  local assembled=""
  for part in "${parts[@]}"; do
    local path="${source_root}/${part}"
    if [[ ! -f "$path" ]]; then
      echo "Missing required Lua part: $path" >&2
      exit 1
    fi

    local content
    content="$(python3 - "$path" <<'PY'
from pathlib import Path
import sys
print(Path(sys.argv[1]).read_text(encoding="utf-8").rstrip(), end="")
PY
)"
    if [[ "$is_midi" == "false" && "$part" == "19_ConfigAndConstants.lua" ]]; then
      local temp_part="${tmp_dir}/19_ConfigAndConstants.lua"
      printf '%s' "$content" > "$temp_part"
      replace_marker_block "$temp_part" "-- DEVICE_PAGE_LABELS_BEGIN" "-- DEVICE_PAGE_LABELS_END" "$labels_file"
      content="$(python3 - "$temp_part" <<'PY'
from pathlib import Path
import sys
print(Path(sys.argv[1]).read_text(encoding="utf-8").rstrip(), end="")
PY
)"
    fi

    if [[ -n "$assembled" ]]; then
      assembled+=$'\r\n\r\n'
    fi
    assembled+="-- ===== BEGIN ${part} ====="$'\r\n'"${content}"$'\r\n'"-- ===== END ${part} ====="
  done

  printf '%s\r\n' "$assembled" | write_text_file "$output_file"
  echo "Built Lua codec: $output_file"

  for pattern in "*.luacodec" "*.png"; do
    while IFS= read -r asset; do
      cp -f "$asset" "$dist_codec_dir/"
      echo "Copied asset to dist: ${dist_codec_dir}/$(basename "$asset")"
    done < <(find "$source_root" -maxdepth 1 -type f -name "$pattern" | LC_ALL=C sort)
  done

  if [[ "$is_midi" == "true" ]]; then
    while IFS= read -r map; do
      cp -f "$map" "$dist_maps_dir/"
      echo "Copied MIDI remotemap to dist: ${dist_maps_dir}/$(basename "$map")"
    done < <(find "$source_root" -maxdepth 1 -type f -name "*.remotemap" | LC_ALL=C sort)
  else
    local map_template="${WORKSPACE_ROOT}/${map_template_relative#./}"
    local output_map="${WORKSPACE_ROOT}/${output_map_relative#./}"
    [[ -f "$map_template" ]] || { echo "DAW map template not found: $map_template" >&2; exit 1; }

    local scopes_file="${tmp_dir}/device_scopes.txt"
    : > "$scopes_file"
    while IFS= read -r file; do
      [[ -s "$scopes_file" ]] && printf '\r\n\r\n' >> "$scopes_file"
      python3 - "$file" >> "$scopes_file" <<'PY'
from pathlib import Path
import sys
print(Path(sys.argv[1]).read_text(encoding="utf-8").strip(), end="")
PY
    done < <(get_device_fragments "$DEVICES_ROOT" "remotemap")

    local temp_map="${tmp_dir}/KeyLab 88 mk3 DAW.remotemap"
    cp -f "$map_template" "$temp_map"
    replace_marker_block "$temp_map" "// DEVICE_SCOPES_BEGIN" "// DEVICE_SCOPES_END" "$scopes_file"
    python3 - "$temp_map" "$output_map" <<'PY'
from pathlib import Path
import sys
src = Path(sys.argv[1]); dst = Path(sys.argv[2]); dst.parent.mkdir(parents=True, exist_ok=True)
dst.write_text(src.read_text(encoding="utf-8").rstrip() + "\r\n", encoding="utf-8", newline="")
PY
    echo "Built DAW remotemap: $output_map"
  fi
}

deploy_all() {
  local dist_codecs_dir="${WORKSPACE_ROOT}/dist/Remote/Codecs/Lua Codecs/Arturia"
  local dist_maps_dir="${WORKSPACE_ROOT}/dist/Remote/Maps/Arturia"
  local deploy_roots=(
    "/Library/Application Support/Reason Studios/Remote"
    "/Library/Application Support/Propellerhead Software/Remote"
    "${HOME}/Library/Application Support/Reason Studios/Remote"
    "${HOME}/Library/Application Support/Propellerhead Software/Remote"
  )

  local any=0
  for root in "${deploy_roots[@]}"; do
    local codecs_dir="${root}/Codecs/Lua Codecs/Arturia"
    local maps_dir="${root}/Maps/Arturia"
    if [[ -d "$root" || "$root" == "${HOME}/Library/Application Support/Reason Studios/Remote" ]]; then
      any=1
      ensure_dir "$codecs_dir"
      ensure_dir "$maps_dir"
      if [[ -d "$dist_codecs_dir" ]]; then
        find "$dist_codecs_dir" -maxdepth 1 -type f -print0 | while IFS= read -r -d '' f; do cp -f "$f" "$codecs_dir/"; done
      fi
      if [[ -d "$dist_maps_dir" ]]; then
        find "$dist_maps_dir" -maxdepth 1 -type f -name "*.remotemap" -print0 | while IFS= read -r -d '' f; do cp -f "$f" "$maps_dir/"; done
      fi
      echo "Deployed codec files to: $codecs_dir"
      echo "Deployed map files to:   $maps_dir"
    fi
  done
  [[ "$any" -eq 0 ]] && echo "No macOS Reason Remote folders found; dist build completed only."
}

build_one_codec "./src/daw" "./dist/Remote/Codecs/Lua Codecs/Arturia/KeyLab 88 mk3 DAW.lua" "./src/daw/KeyLab 88 mk3 DAW.base.remotemap" "./dist/Remote/Maps/Arturia/KeyLab 88 mk3 DAW.remotemap" "false"
build_one_codec "./src/daw" "./dist/Remote/Codecs/Lua Codecs/Arturia/KeyLab 61 mk3 DAW.lua" "./src/daw/KeyLab 61 mk3 DAW.base.remotemap" "./dist/Remote/Maps/Arturia/KeyLab 61 mk3 DAW.remotemap" "false"
build_one_codec "./src/midi" "./dist/Remote/Codecs/Lua Codecs/Arturia/KeyLab 88 mk3 MIDI.lua" "" "" "true"
build_one_codec "./src/midi" "./dist/Remote/Codecs/Lua Codecs/Arturia/KeyLab 61 mk3 MIDI.lua" "" "" "true"
deploy_all
