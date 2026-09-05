param(
    [ValidateRange(1, 65535)]
    [int]$Port = 34872
)

$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
$rojo = Get-Command rojo -ErrorAction SilentlyContinue

if ($null -eq $rojo) {
    throw "Rojo is not installed. Install Rokit, run 'rokit install' in the project root, and reopen the terminal."
}

Push-Location $projectRoot
try {
    Write-Host "Starting InfiniteWorldsRNG sync at http://127.0.0.1:$Port"
    & $rojo.Source serve default.project.json --port $Port

    if ($LASTEXITCODE -ne 0) {
        throw "Rojo serve failed with exit code $LASTEXITCODE."
    }
}
finally {
    Pop-Location
}
