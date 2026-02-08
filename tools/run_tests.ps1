param(
    [Parameter(Mandatory = $false)]
    [string]$GodotPath = "",
    [Parameter(Mandatory = $false)]
    [int]$QuitAfter = 240
)

$ErrorActionPreference = "Stop"

function Resolve-GodotConsolePath {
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

    throw "Godot console executable not found. Pass -GodotPath or add it to PATH."
}

$godot = Resolve-GodotConsolePath -RequestedPath $GodotPath
& $godot --headless --path . -s tests/run_tests.gd --quit-after $QuitAfter
if ($LASTEXITCODE -ne 0) {
    throw "Godot tests failed with exit code $LASTEXITCODE."
}
