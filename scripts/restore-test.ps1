#Requires -Version 5.1
param(
    [string]$BackupFile
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$backupDir = Join-Path $repoRoot 'backups'

if (-not $BackupFile) {
    $latest = Get-ChildItem -Path $backupDir -Filter 'backup-*.sql' | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if (-not $latest) {
        throw "Aucune sauvegarde trouvée dans $backupDir. Exécutez d'abord .\scripts\backup.ps1"
    }
    $BackupFile = $latest.FullName
}

if (-not (Test-Path $BackupFile)) {
    throw "Fichier de sauvegarde introuvable : $BackupFile"
}

$hashFile = "$BackupFile.sha256"
if (Test-Path $hashFile) {
    $expectedHash = (Get-Content $hashFile -Raw).Trim()
    $actualHash = (Get-FileHash -Path $BackupFile -Algorithm SHA256).Hash
    if ($expectedHash -ne $actualHash) {
        throw "Échec de vérification d'intégrité SHA-256 pour $BackupFile"
    }
    Write-Host "Intégrité SHA-256 vérifiée avant restauration."
}

$tempContainer = 'infra-recovery-restore-test'
$testDb = 'restore_verify'
$testUser = 'restore_admin'
$testPass = 'restore_demo_only'

$elapsed = Measure-Command {
    try {
        docker rm -f $tempContainer 2>$null | Out-Null

        docker run -d --name $tempContainer `
            -e POSTGRES_DB=$testDb `
            -e POSTGRES_USER=$testUser `
            -e POSTGRES_PASSWORD=$testPass `
            postgres:16-alpine | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "Échec du démarrage du conteneur jetable." }

        $ready = $false
        for ($i = 0; $i -lt 20; $i++) {
            docker exec $tempContainer pg_isready -U $testUser -d $testDb 2>$null | Out-Null
            if ($LASTEXITCODE -eq 0) { $ready = $true; break }
            Start-Sleep -Seconds 1
        }
        if (-not $ready) { throw "Le conteneur jetable n'a pas répondu à temps." }

        Get-Content $BackupFile -Raw | docker exec -i $tempContainer psql -U $testUser -d $testDb -v ON_ERROR_STOP=1 | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "Échec de la restauration SQL." }

        $count = (docker exec $tempContainer psql -U $testUser -d $testDb -t -A -c "SELECT COUNT(*) FROM demo_assets;").Trim()
        $ctrl = (docker exec $tempContainer psql -U $testUser -d $testDb -t -A -c "SELECT service_name FROM demo_assets WHERE asset_code = 'CTRL-2026';").Trim()

        Write-Host "Sauvegarde restaurée : $BackupFile"
        Write-Host "Nombre de lignes vérifié : $count"
        Write-Host "Donnée de contrôle (CTRL-2026) : $ctrl"
    }
    finally {
        docker rm -f $tempContainer 2>$null | Out-Null
    }
}

Write-Host ("Temps de restauration observé en labo : {0:N2} s (mesure de labo, pas un engagement de production)." -f $elapsed.TotalSeconds)
