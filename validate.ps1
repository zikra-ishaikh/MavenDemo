$ErrorActionPreference = 'Stop'

$requiredFiles = @('index.html', 'styles.css', 'script.js')
foreach ($file in $requiredFiles) {
    $path = Join-Path -Path $PSScriptRoot -ChildPath $file
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        throw "Required site file is missing: $file"
    }
}

$htmlPath = Join-Path -Path $PSScriptRoot -ChildPath 'index.html'
$html = Get-Content -LiteralPath $htmlPath -Raw
if ($html -notmatch '(?i)<!doctype\s+html>') {
    throw 'index.html must begin with an HTML doctype.'
}

Write-Output 'Validation passed: required files exist and index.html has a doctype.'
