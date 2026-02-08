param(
    [Parameter(Mandatory = $false)]
    [ValidateSet("format", "format-check", "lint", "validate-json", "check")]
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

function Invoke-DialogueValidation {
    if (Get-Command uv -ErrorAction SilentlyContinue) {
        uv run --no-project python tools/validate_dialogues.py
        if ($LASTEXITCODE -ne 0) {
            throw "Dialogue JSON validation failed."
        }
        return
    }
    if (Get-Command python3 -ErrorAction SilentlyContinue) {
        python3 tools/validate_dialogues.py
        if ($LASTEXITCODE -ne 0) {
            throw "Dialogue JSON validation failed."
        }
        return
    }
    throw "Python 3 interpreter not found. Install Python 3 to run JSON validation."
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
    "validate-json" {
        Invoke-DialogueValidation
        break
    }
    "check" {
        Invoke-DialogueValidation
        Invoke-GdFormatCheck
        Invoke-GdLint
        break
    }
}
