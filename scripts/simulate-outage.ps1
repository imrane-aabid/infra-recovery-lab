#Requires -Version 5.1
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
Push-Location $repoRoot
try {
    Write-Host "Simulation de panne : arrêt uniquement du conteneur 'db' du labo..."
    docker compose stop db
    if ($LASTEXITCODE -ne 0) {
        throw "Impossible d'arrêter le conteneur db."
    }

    Write-Host "`nÉtat constaté :"
    docker compose ps db

    Write-Host "`nDiagnostic bref :"
    Write-Host "- Conteneur cible : infra-recovery-db (arrêté volontairement)"
    Write-Host "- Impact : service PostgreSQL interne indisponible ; volume pg_data conservé"
    Write-Host "- Autres services/réseaux : non modifiés"
}
finally {
    Pop-Location
}
