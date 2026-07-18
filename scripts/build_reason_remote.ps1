param(
    [switch]$NoDeploy,
    [switch]$NoDist
)

$ErrorActionPreference = "Stop"

function Resolve-NormalizedPath([string]$base, [string]$child) {
    return [System.IO.Path]::GetFullPath((Join-Path $base $child))
}

function Ensure-Directory([string]$path) {
    if (-not (Test-Path $path)) {
        New-Item -ItemType Directory -Path $path -Force | Out-Null
    }
}

function Ensure-ParentDirectory([string]$path) {
    $parent = Split-Path -Parent $path
    Ensure-Directory $parent
}

function Write-Utf8NoBomFile([string]$Path, [string]$Content) {
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($Path, $Content, $utf8NoBom)
}

$workspaceRoot = Split-Path -Parent $PSScriptRoot
$devicesRoot = Resolve-NormalizedPath $workspaceRoot "src\devices"

function Get-OrderedLuaParts([string]$root, [bool]$midiBuild) {
    if ($midiBuild) {
        $ordered = @(
            "00M_Header.lua",
            "10M_State.lua",
            "20M_ItemsAndInputs.lua",
            "30M_DefaultsAndMappings.lua",
            "40M_Utils.lua",
            "50M_MidiBuilders.lua",
            "60M_OutputLogic.lua",
            "70M_RemoteCallbacks.lua"
        )
    }
    else {
        $ordered = @(
            "00_Header.lua",
            "10_State.lua",
            "11_Icons.lua",
            "12_Colors.lua",
            "13_Leds.lua",
            "19_ConfigAndConstants.lua",
            "20_ItemsAndInputs.lua",
            "30_DefaultsAndMappings.lua",
            "40_Utils.lua",
            "50_MidiBuilders.lua",
            "60_OutputLogic.lua",
            "70_RemoteCallbacks.lua"
        )
    }

    $parts = @()
    foreach ($name in $ordered) {
        $fullPath = Join-Path $root $name
        if (-not (Test-Path $fullPath)) {
            throw "Missing required Lua part: $fullPath"
        }
        $parts += $fullPath
    }
    return $parts
}

function Get-DeviceFragments([string]$root, [string]$extension) {
    if (-not (Test-Path $root)) { return @() }
    return Get-ChildItem -Path $root -Recurse -File -Filter "*.$extension" | Sort-Object FullName
}

function Replace-MarkerBlock([string]$content, [string]$beginMarker, [string]$endMarker, [string]$replacement) {
    $escapedBegin = [regex]::Escape($beginMarker)
    $escapedEnd = [regex]::Escape($endMarker)
    $pattern = "(?s)($escapedBegin\s*\r?\n)(.*?)($escapedEnd)"
    $newContent = [regex]::Replace($content, $pattern, ('$1' + $replacement + "`r`n" + '$3'))
    if ($newContent -eq $content) {
        throw "Could not find marker block $beginMarker ... $endMarker"
    }
    return $newContent
}

function Get-DeployRoots {
    $roots = New-Object System.Collections.Generic.List[string]

    $machineCandidates = @(
        "C:\ProgramData\Reason Studios\Remote",
        "C:\ProgramData\Propellerhead Software\Remote"
    )

    foreach ($candidate in $machineCandidates) {
        if (Test-Path $candidate) {
            [void]$roots.Add($candidate)
        }
    }

    if ($env:APPDATA) {
        $userCandidates = @(
            (Join-Path $env:APPDATA "Reason Studios\Remote"),
            (Join-Path $env:APPDATA "Propellerhead Software\Remote")
        )
        foreach ($candidate in $userCandidates) {
            if (Test-Path $candidate) {
                [void]$roots.Add($candidate)
            }
        }
    }

    if ($roots.Count -eq 0) {
        [void]$roots.Add("C:\ProgramData\Reason Studios\Remote")
    }

    return $roots | Select-Object -Unique
}

function Build-OneCodec {
    param(
        [string]$SourceRootRelative,
        [string]$OutputFileRelative,
        [string]$MapTemplateRelative,
        [string]$OutputMapRelative,
        [bool]$IsMidiBuild
    )

    $sourceRoot = Resolve-NormalizedPath $workspaceRoot $SourceRootRelative
    if (-not (Test-Path $sourceRoot)) {
        throw "Source folder not found: $sourceRoot"
    }

    $outputFile = Resolve-NormalizedPath $workspaceRoot $OutputFileRelative
    $outputMap = $null
    $mapTemplate = $null
    if (-not $IsMidiBuild) {
        $mapTemplate = Resolve-NormalizedPath $workspaceRoot $MapTemplateRelative
        $outputMap = Resolve-NormalizedPath $workspaceRoot $OutputMapRelative
    }

    $distCodecDir = Split-Path -Parent $outputFile
    $distMapsDir = Resolve-NormalizedPath $workspaceRoot ".\dist\Remote\Maps\Arturia"

    Ensure-Directory $distCodecDir
    Ensure-Directory $distMapsDir

    $parts = Get-OrderedLuaParts -root $sourceRoot -midiBuild:$IsMidiBuild
    $assembled = @()

    $devicePageLabelBlock = ""
    if (-not $IsMidiBuild) {
        $deviceLuaFiles = Get-DeviceFragments -root $devicesRoot -extension "lua"
        $devicePageLabelBlock = (($deviceLuaFiles | ForEach-Object {
            (Get-Content $_.FullName -Raw).Trim()
        }) -join "`r`n`r`n")
    }

    foreach ($part in $parts) {
        $name = Split-Path -Leaf $part
        $content = Get-Content $part -Raw

        if ((-not $IsMidiBuild) -and $name -eq "19_ConfigAndConstants.lua") {
            $content = Replace-MarkerBlock `
                -content $content `
                -beginMarker "-- DEVICE_PAGE_LABELS_BEGIN" `
                -endMarker "-- DEVICE_PAGE_LABELS_END" `
                -replacement $devicePageLabelBlock
        }

        $assembled += "-- ===== BEGIN $name =====`r`n$($content.TrimEnd())`r`n-- ===== END $name ====="
    }

    Ensure-ParentDirectory $outputFile
    Write-Utf8NoBomFile -Path $outputFile -Content (($assembled -join "`r`n`r`n") + "`r`n")
    Write-Host "Built Lua codec: $outputFile"

    if (-not $NoDist) {
        foreach ($pattern in @("*.luacodec", "*.png")) {
            $assets = Get-ChildItem -Path $sourceRoot -File -Filter $pattern -ErrorAction SilentlyContinue
            foreach ($asset in $assets) {
                $dest = Join-Path $distCodecDir $asset.Name
                Copy-Item $asset.FullName $dest -Force
                Write-Host "Copied asset to dist: $dest"
            }
        }

        if ($IsMidiBuild) {
            $sourceMaps = Get-ChildItem -Path $sourceRoot -File -Filter "*.remotemap" -ErrorAction SilentlyContinue
            foreach ($map in $sourceMaps) {
                $dest = Join-Path $distMapsDir $map.Name
                Copy-Item $map.FullName $dest -Force
                Write-Host "Copied MIDI remotemap to dist: $dest"
            }
        }
        else {
            if (-not (Test-Path $mapTemplate)) {
                throw "DAW map template not found: $mapTemplate"
            }

            $deviceMapFiles = Get-DeviceFragments -root $devicesRoot -extension "remotemap"
            $deviceScopeBlock = (($deviceMapFiles | ForEach-Object {
                (Get-Content $_.FullName -Raw).Trim()
            }) -join "`r`n`r`n")

            $template = Get-Content $mapTemplate -Raw
            $mapContent = Replace-MarkerBlock `
                -content $template `
                -beginMarker "// DEVICE_SCOPES_BEGIN" `
                -endMarker "// DEVICE_SCOPES_END" `
                -replacement $deviceScopeBlock

            Ensure-ParentDirectory $outputMap
            Write-Utf8NoBomFile -Path $outputMap -Content ($mapContent.TrimEnd() + "`r`n")
            Write-Host "Built DAW remotemap: $outputMap"
        }
    }

    return @{
        DistCodecDir = $distCodecDir
    }
}

function Deploy-AllArtifacts([hashtable[]]$Builds) {
    if ($NoDeploy) {
        Write-Host "Deployment disabled by -NoDeploy."
        return
    }

    $deployRoots = Get-DeployRoots
    foreach ($deployRoot in $deployRoots) {
        $deployCodecsDir = Join-Path $deployRoot "Codecs\Lua Codecs\Arturia"
        $deployMapsDir = Join-Path $deployRoot "Maps\Arturia"

        Ensure-Directory $deployCodecsDir
        Ensure-Directory $deployMapsDir

        foreach ($build in $Builds) {
            if (Test-Path $build.DistCodecDir) {
                Get-ChildItem -Path $build.DistCodecDir -File | ForEach-Object {
                    $dest = Join-Path $deployCodecsDir $_.Name
                    Copy-Item $_.FullName $dest -Force
                }
            }
        }

        $globalDistMapsDir = Resolve-NormalizedPath $workspaceRoot ".\dist\Remote\Maps\Arturia"
        if (Test-Path $globalDistMapsDir) {
            Get-ChildItem -Path $globalDistMapsDir -File -Filter "*.remotemap" | ForEach-Object {
                $dest = Join-Path $deployMapsDir $_.Name
                Copy-Item $_.FullName $dest -Force
            }
        }

        Write-Host "Deployed codec files to: $deployCodecsDir"
        Write-Host "Deployed map files to:   $deployMapsDir"
    }
}

$dawBuild = Build-OneCodec `
    -SourceRootRelative ".\src\daw" `
    -OutputFileRelative ".\dist\Remote\Codecs\Lua Codecs\Arturia\KeyLab 88 mk3 DAW.lua" `
    -MapTemplateRelative ".\src\daw\KeyLab 88 mk3 DAW.base.remotemap" `
    -OutputMapRelative ".\dist\Remote\Maps\Arturia\KeyLab 88 mk3 DAW.remotemap" `
    -IsMidiBuild:$false

$daw61Build = Build-OneCodec `
    -SourceRootRelative ".\src\daw" `
    -OutputFileRelative ".\dist\Remote\Codecs\Lua Codecs\Arturia\KeyLab 61 mk3 DAW.lua" `
    -MapTemplateRelative ".\src\daw\KeyLab 61 mk3 DAW.base.remotemap" `
    -OutputMapRelative ".\dist\Remote\Maps\Arturia\KeyLab 61 mk3 DAW.remotemap" `
    -IsMidiBuild:$false

$midiBuild = Build-OneCodec `
    -SourceRootRelative ".\src\midi" `
    -OutputFileRelative ".\dist\Remote\Codecs\Lua Codecs\Arturia\KeyLab 88 mk3 MIDI.lua" `
    -MapTemplateRelative "" `
    -OutputMapRelative "" `
    -IsMidiBuild:$true

$midi61Build = Build-OneCodec `
    -SourceRootRelative ".\src\midi" `
    -OutputFileRelative ".\dist\Remote\Codecs\Lua Codecs\Arturia\KeyLab 61 mk3 MIDI.lua" `
    -MapTemplateRelative "" `
    -OutputMapRelative "" `
    -IsMidiBuild:$true

Deploy-AllArtifacts -Builds @($dawBuild, $daw61Build, $midiBuild, $midi61Build)
