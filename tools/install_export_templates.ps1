param(
    [Parameter(Mandatory = $false)]
    [string]$ReleaseTag = "4.6-stable",
    [Parameter(Mandatory = $false)]
    [string]$TemplateVersion = "4.6.stable"
)

$ErrorActionPreference = "Stop"

$downloadUrl = "https://github.com/godotengine/godot/releases/download/$ReleaseTag/Godot_v$ReleaseTag" + "_export_templates.tpz"
$tempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("godot_templates_" + [Guid]::NewGuid().ToString("N"))
$archivePath = Join-Path $tempDir "export_templates.tpz"
$extractDir = Join-Path $tempDir "extracted"
$targetDir = Join-Path $env:APPDATA "Godot\export_templates\$TemplateVersion"

New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
New-Item -ItemType Directory -Path $extractDir -Force | Out-Null
New-Item -ItemType Directory -Path $targetDir -Force | Out-Null

try {
    Invoke-WebRequest -Uri $downloadUrl -OutFile $archivePath
    Expand-Archive -Path $archivePath -DestinationPath $extractDir -Force

    $templatesSource = Join-Path $extractDir "templates"
    if (-not (Test-Path $templatesSource)) {
        $nestedTemplates = Get-ChildItem -Path $extractDir -Directory -Recurse |
            Where-Object { $_.Name -eq "templates" } |
            Select-Object -First 1
        if ($nestedTemplates -eq $null) {
            throw "Failed to locate templates directory in archive."
        }
        $templatesSource = $nestedTemplates.FullName
    }

    Copy-Item -Path (Join-Path $templatesSource "*") -Destination $targetDir -Recurse -Force
    Write-Host "Installed export templates to: $targetDir"
}
finally {
    if (Test-Path $tempDir) {
        Remove-Item -Path $tempDir -Recurse -Force
    }
}
