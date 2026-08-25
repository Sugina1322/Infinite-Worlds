$ErrorActionPreference = "Stop"

$rojo = Get-Command rojo -ErrorAction SilentlyContinue

if ($null -eq $rojo) {
    throw "Rojo is not installed. Install Rokit, run 'rokit install' in the project root, and reopen the terminal."
}

& $rojo.Source plugin install
