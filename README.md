![](https://amusic.gr/codec_banner.png)

![Version](https://img.shields.io/badge/version-1.0.0-blue)
![Lua](https://img.shields.io/badge/language-Lua-2C2D72)
![PowerShell](https://img.shields.io/badge/language-PowerShell-5391FE)
![Platform](https://img.shields.io/badge/platform-Reason%20Remote-orange)
![Arturia](https://img.shields.io/badge/hardware-Arturia%20KeyLab%20mk3-black)

# Arturia KeyLab mk3 Reason Remote Codec

A custom Remote codec and Remote map for integrating **Arturia KeyLab mk3** controllers with **Reason** in **DAW mode**.

This project provides:

- transport control with LED feedback
- screen integration for the mk3 display
- mixer, master section, and device control
- page-aware device navigation
- support for built-in Reason instruments, effects, utilities, and players
- a modular source layout so contributors can improve individual device mappings without touching giant monolithic files

## Supported hardware

This codec is designed for the **Arturia KeyLab mk3 family**.

It has been developed primarily against the **KeyLab 88 mk3** and includes dedicated **KeyLab 61 mk3** DAW and MIDI definitions.

If Reason does not auto-detect your model correctly, manually add the matching 61- or 88-key control surface in Reason’s preferences.

## Important note about Arturia VST plugins

**Arturia VST plugins currently break the integration of this codec.**

If an Arturia VST plugin is loaded and focused in Reason, it may interfere with the expected DAW-mode behavior of the mk3 and disrupt this codec’s integration.

This is a known limitation of how the Remote framework in Reason works, as of Reason 13. There is no workaround currently.

---

## Features

- Full DAW-mode Reason codec for KeyLab mk3
- Auto-detection support
- Transport buttons with LED feedback
- Main screen rendering with contextual display
- Mixer and master-section control
- Device paging with banked page support
- Touch-sensitive popup feedback for encoders and faders
- Device icon support in Remote maps
- Modular per-device source structure for easier contribution

---

## End-user installation

If you are an end user and only want to use the codec, you only need the files from the **`dist`** folder.

### Windows installation

Copy the contents of the dist\Remote folder to:

```text
C:\ProgramData\Propellerhead Software\Remote\
```

Depending on your Reason version and installation, the vendor folder may still use older `Propellerhead Software` naming.

### macOS installation

Copy the contents of the dist\Remote folder to:

```text
/Library/Application Support/Propellerhead Software/Remote/
```

Depending on the installed Reason version, the folder naming may vary slightly, but the `Remote/Codecs/Lua Codecs` and `Remote/Maps` structure remains the important part.

---

## How to add the control surface in Reason

1. First, set your Arturia Keylab mk3 surface's DAW protocol to Reason (Settings -> Global -> DAW Protocol).
2. Then, put your Arturia in DAW mode (Prog -> DAW).

After copying the files:

1. Launch Reason.
2. Open **Preferences**.
3. Go to **Control Surfaces**.
4. Click **Auto-detect Surfaces**.

If Reason detects your KeyLab mk3 automatically, it should add the codec by itself.

If it does **not** auto-detect correctly, especially on non-88 mk3 models:

1. Click **Add Manually**
2. Choose:
   - **Manufacturer:** Arturia
   - **Model:** KeyLab 61 mk3 DAW or KeyLab 88 mk3 DAW
3. Assign the correct **DAW-mode MIDI input/output ports**

---

## Auto scan / auto-detection

If auto-scan does not work, manual addition is the fallback.

## Surface Locking

You do **NOT** need to lock Arturia to a specific device in order to control it. In fact, locking the device will cripple the functionality.

---

## Navigation

Use the Main Rotary Encoder to navigate through the song's tracks. The LCD soft buttons will change depending on the device you are focused on.
The top two right buttons will navigate around the available pages of remote controls for the selected device. The page name will appear on the top left, and the page index right next to it.

The two bottom right buttons will cycle through the patches of the device (if any are available), and finally the two bottom left buttons will Mute/Solo the selected track.

## Device control behavior

Built-in Reason devices are controllable through this codec as long as they are exposed through a **track context** in Reason.

In practice, this means:

- if you want to remote-control a device, create or select a track for it
- once the device is in track focus, the codec can page and control its mapped parameters

This is especially relevant for utility devices that do not normally feel like “playable” instruments. If they live on a track and Reason focuses them, they can still be controlled through the codec.

---

## Known limitations

- Arturia VST plugins can interfere with this codec and break integration
- KeyLab mk3 models may require manual setup if Reason cannot distinguish the family-level identity response
- third-party Rack Extensions and VST mappings are not guaranteed in the initial release
- some devices expose very large remote surfaces, so mappings are intentionally curated rather than exhaustive
- As Keylab Mk3 no longer includes the additional buttons under the faders, a lot of remote button functionality has been assigned to faders instead.

---

# Development

## Project structure

```text
src/
  daw/
    ... fixed codec source files ...
    KeyLab 61 mk3 DAW.base.remotemap
    KeyLab 88 mk3 DAW.base.remotemap

  midi/
    ... MIDI-mode codec sources ...

  devices/
    reason/
      instruments/
      effects/
      utilities/
      players/

    community/
      instruments/
      effects/
      utilities/
      players/

scripts/
  build_reason_remote.ps1

dist/
  Remote/
    Codecs/
    Maps/
```

### Device fragments

Each device is defined by **two files**:

- one `.lua` file for page labels
- one `.remotemap` file for the corresponding Remote scope

This keeps contributions localized and greatly reduces merge conflicts.

---

## Requirements for development

To work on the source version of this project, you need:

- **Visual Studio Code**
- the **Run On Save** extension by **emeraldwalk**
- **PowerShell** available from the command line

### Recommended VSCode extension

Install:

- **emeraldwalk.runonsave**

This project is set up so saving source files can automatically rebuild the generated codec files.

---

## Development setup

1. Clone or extract the repository.
2. Open the repository folder in **VSCode**.
3. Install the **Run On Save** extension by emeraldwalk.
4. Make sure the workspace or user settings include the proper run-on-save command for `scripts/build_reason_remote.ps1`.
5. Save a source file to trigger a rebuild.
6. The built codec and map files will be written to the `dist/` folder.

### Build script

The build script is:

```powershell
scripts/build_reason_remote.ps1
```

It assembles:

- the final concatenated Lua codec from the DAW source files
- generated device page-label entries from `src/devices/**`
- generated Remote map device scopes from `src/devices/**`

---

## Contributor notes

### Adding or improving a device

To add or improve a device mapping:

1. Find the correct category under:

```text
src/devices/reason/
```

or, for non-core/community content:

```text
src/devices/community/
```

2. Add or edit the matching pair of files:

- `device_name.lua`
- `device_name.remotemap`

### Page rules

Keep page labels short enough to fit the mk3 soft-button display cleanly.

Page banking rules:

- **1–7 pages**: use `Page`
- **8–14 pages**: use `Page` + `Page2`
- **15–21 pages**: use `Page` + `Page2` + `Page3`

### Scope of this project

The initial supported scope is:

- built-in Reason devices
- mixer/master/document integration
- KeyLab mk3 DAW-mode support

Third-party Rack Extensions and arbitrary VST plugin integrations are outside the guaranteed support scope and are expected to be expanded by contributors over time.

---


## Credits

Project by **Sotiris Varotsis**.

Contributions for improved device layouts, additional device support, and bug fixes are welcome.

---

## License

CC0-1.0
