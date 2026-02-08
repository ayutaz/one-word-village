$ErrorActionPreference = "Stop"

$repoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
Push-Location $repoRoot
try {
    & (Join-Path $PSScriptRoot "quality.ps1") -Task check
    & (Join-Path $PSScriptRoot "run_tests.ps1")
}
finally {
    Pop-Location
}
