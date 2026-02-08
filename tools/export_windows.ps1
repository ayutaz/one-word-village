param(
    [Parameter(Mandatory = $false)]
    [string]$GodotPath = "",
    [Parameter(Mandatory = $false)]
    [string]$Preset = "Windows Desktop",
    [Parameter(Mandatory = $false)]
    [string]$OutputPath = "build/windows/OneWordVillage.exe"
)

$ErrorActionPreference = "Stop"

function Resolve-GodotPath {
    param([string]$RequestedPath)

    if ($RequestedPath -ne "") {
        if (Test-Path $RequestedPath) {
            return (Resolve-Path $RequestedPath).Path
        }
        throw "Specified Godot path was not found: $RequestedPath"
    }

    $commandCandidates = @(
        "godot_console",
        "godot_console.exe",
        "Godot_v4.6-stable_win64_console.exe",
        "godot"
    )

    foreach ($commandName in $commandCandidates) {
        $command = Get-Command $commandName -ErrorAction SilentlyContinue
        if ($command -ne $null) {
            return $command.Source
        }
    }

    if ($env:LOCALAPPDATA) {
        $wingetPath = Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Links\godot_console.exe"
        if (Test-Path $wingetPath) {
            return $wingetPath
        }
    }

    throw "Godot executable not found. Pass -GodotPath or add it to PATH."
}

$godot = Resolve-GodotPath -RequestedPath $GodotPath
$targetDir = Split-Path -Parent $OutputPath
if ($targetDir -and -not (Test-Path $targetDir)) {
    New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
}

& $godot --headless --path . --export-release $Preset $OutputPath
if ($LASTEXITCODE -ne 0) {
    throw "Windows export failed with exit code $LASTEXITCODE."
}
