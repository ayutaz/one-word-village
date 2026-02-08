param(
    [Parameter(Mandatory = $false)]
    [ValidateSet("format", "format-check", "lint", "check")]
    [string]$Task = "check"
)

$ErrorActionPreference = "Stop"
$GdToolkitSpec = "gdtoolkit==4.5.0"

function Invoke-GdFormat {
    uvx --from $GdToolkitSpec gdformat .
}

function Invoke-GdFormatCheck {
    uvx --from $GdToolkitSpec gdformat -c .
}

function Invoke-GdLint {
    uvx --from $GdToolkitSpec gdlint .
}

switch ($Task) {
    "format" {
        Invoke-GdFormat
        break
    }
    "format-check" {
        Invoke-GdFormatCheck
        break
    }
    "lint" {
        Invoke-GdLint
        break
    }
    "check" {
        Invoke-GdFormatCheck
        Invoke-GdLint
        break
    }
}
