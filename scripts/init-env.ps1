#Requires -Version 5.1
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$envExample = Join-Path $repoRoot '.env.example'
$envFile = Join-Path $repoRoot '.env'

if (Test-Path $envFile) {
    Write-Host ".env existe déjà : aucune modification effectuée."
    exit 0
}

if (-not (Test-Path $envExample)) {
    throw "Fichier .env.example introuvable."
}

$bytes = New-Object byte[] 18
[System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
$demoPassword = [Convert]::ToBase64String($bytes) -replace '[+/=]', 'A'

$content = (Get-Content $envExample -Raw) -replace 'CHANGE_ME_DEMO_ONLY', $demoPassword
Set-Content -Path $envFile -Value $content -Encoding UTF8

Write-Host ".env généré localement avec un mot de passe de démonstration aléatoire."
