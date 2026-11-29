<#
.SYNOPSIS
    Prueba de Integridad de Respaldos con Checksum SHA-256 - TRAVELINK
.DESCRIPTION
    Verifica que el archivo de respaldo coincida exactamente con su hash criptográfico SHA-256.
#>
[CmdletBinding()]
param(
    [string]$BackupDir = ""
)

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
if ([string]::IsNullOrWhiteSpace($BackupDir)) {
    $BackupDir = Resolve-Path "$ScriptDir\..\backups"
}

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " [MANTENIMIENTO] Verificación de Integridad SHA-256" -ForegroundColor Cyan
Write-Host " Directorio: $BackupDir" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

$backups = Get-ChildItem -Path $BackupDir -Filter "*.sql.gz"
if ($backups.Count -eq 0) {
    Write-Warning "[AVISO] No se encontraron archivos .sql.gz en $BackupDir."
    exit 0
}

$allOk = $true
foreach ($b in $backups) {
    $shaFile = "$($b.FullName).sha256"
    if (Test-Path $shaFile) {
        $expectedHash = (Get-Content $shaFile).Trim().Split(" ")[0]
        $actualHash = (Get-FileHash -Path $b.FullName -Algorithm SHA256).Hash.ToLower()
        if ($actualHash -eq $expectedHash.ToLower()) {
            Write-Host "[OK] $($b.Name): Checksum coincidente ($actualHash)" -ForegroundColor Green
        } else {
            Write-Error "[CORRUPCIÓN] $($b.Name): El hash real ($actualHash) no coincide con el esperado ($expectedHash)."
            $allOk = $false
        }
    } else {
        Write-Warning "[AVISO] $($b.Name) no tiene archivo .sha256 asociado."
    }
}

if ($allOk) {
    Write-Host "[ÉXITO] Todos los respaldos verificados conservan integridad." -ForegroundColor Green
} else {
    exit 1
}
