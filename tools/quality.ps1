param(
    [Parameter(Mandatory = $false)]
    [ValidateSet("format", "format-check", "lint", "check")]
    [string]$Task = "check"
)

$ErrorActionPreference = "Stop"

function Invoke-GdFormat {
    uvx --from gdtoolkit gdformat .
}

function Invoke-GdFormatCheck {
    uvx --from gdtoolkit gdformat -c .
}

function Invoke-GdLint {
    uvx --from gdtoolkit gdlint .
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
