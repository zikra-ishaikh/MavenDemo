param(
    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$Destination
)

$ErrorActionPreference = 'Stop'
$sourceDirectory = [System.IO.Path]::GetFullPath($PSScriptRoot)
$destinationDirectory = [System.IO.Path]::GetFullPath($Destination)

if ($sourceDirectory.TrimEnd('\') -eq $destinationDirectory.TrimEnd('\')) {
    throw 'The deploy destination cannot be the project source directory.'
}

$siteFiles = @('index.html', 'styles.css', 'script.js')
foreach ($file in $siteFiles) {
    $source = Join-Path -Path $sourceDirectory -ChildPath $file
    if (-not (Test-Path -LiteralPath $source -PathType Leaf)) {
        throw "Cannot deploy; required site file is missing: $file"
    }
}

New-Item -ItemType Directory -Path $destinationDirectory -Force | Out-Null
foreach ($file in $siteFiles) {
    Copy-Item -LiteralPath (Join-Path -Path $sourceDirectory -ChildPath $file) `
        -Destination $destinationDirectory -Force
}

Write-Output "Deployed $($siteFiles.Count) site files to $destinationDirectory"
