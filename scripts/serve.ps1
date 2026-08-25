$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
$rojo = Get-Command rojo -ErrorAction SilentlyContinue

if ($null -eq $rojo) {
    throw "Rojo is not installed. Install Rokit, run 'rokit install' in the project root, and reopen the terminal."
}

Push-Location $projectRoot
try {
    & $rojo.Source serve default.project.json
}
finally {
    Pop-Location
}
