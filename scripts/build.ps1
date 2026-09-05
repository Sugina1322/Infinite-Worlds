$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
$outputDirectory = Join-Path $projectRoot "build"
$outputFile = Join-Path $outputDirectory "InfiniteWorldsRNG.rbxlx"
$rojo = Get-Command rojo -ErrorAction SilentlyContinue

if ($null -eq $rojo) {
    throw "Rojo is not installed. Install Rokit, run 'rokit install' in the project root, and reopen the terminal."
}

New-Item -ItemType Directory -Path $outputDirectory -Force | Out-Null

Push-Location $projectRoot
try {
    & $rojo.Source build default.project.json --output $outputFile
    if ($LASTEXITCODE -ne 0) {
        throw "Rojo build failed with exit code $LASTEXITCODE."
    }
}
finally {
    Pop-Location
}
