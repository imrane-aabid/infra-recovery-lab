#Requires -Version 5.1
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$envFile = Join-Path $repoRoot '.env'
if (-not (Test-Path $envFile)) {
    throw "Fichier .env manquant. Exécutez d'abord .\scripts\init-env.ps1"
}

$envVars = @{}
Get-Content $envFile | ForEach-Object {
    if ($_ -match '^\s*([^#][^=]+)=(.*)$') {
        $envVars[$matches[1].Trim()] = $matches[2].Trim()
    }
}

$dbName = $envVars['POSTGRES_DB']
$dbUser = $envVars['POSTGRES_USER']
$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$backupDir = Join-Path $repoRoot 'backups'
$backupPath = Join-Path $backupDir "backup-$timestamp.sql"

Push-Location $repoRoot
try {
    docker compose exec -T db pg_dump -U $dbUser -d $dbName --clean --if-exists | Out-File -FilePath $backupPath -Encoding utf8
    if ($LASTEXITCODE -ne 0) {
        throw "Échec de pg_dump (code $LASTEXITCODE)."
    }

    $fileInfo = Get-Item $backupPath
    if ($fileInfo.Length -eq 0) {
        throw "La sauvegarde générée est vide : $backupPath"
    }

    $hasTable = Select-String -Path $backupPath -Pattern 'demo_assets' -Quiet
    if (-not $hasTable) {
        throw "La sauvegarde ne contient pas la table attendue (demo_assets)."
    }

    $hash = (Get-FileHash -Path $backupPath -Algorithm SHA256).Hash
    $hashFile = "$backupPath.sha256"
    Set-Content -Path $hashFile -Value $hash -Encoding ASCII

    Write-Host "Sauvegarde créée et vérifiée : $backupPath ($($fileInfo.Length) octets)"
    Write-Host "Empreinte SHA-256 enregistrée : $hashFile"
}
finally {
    Pop-Location
}
