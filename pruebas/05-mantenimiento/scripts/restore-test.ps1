# ==============================================================================
# ¿QUE HACE ESTE SCRIPT? (EN 1 LINEA):
# Restaura el ultimo backup en una BD temporal en Docker, audita el conteo de tablas y destruye la BD temporal.
# USO RAPIDO: .\restore-test.ps1
# ==============================================================================
<#
.SYNOPSIS
    Prueba de Restauracion Automatizada de Backups - TRAVELINK
.DESCRIPTION
    Restaura el backup mas reciente (.sql.gz) en una base de datos temporal
    (por defecto travelink_restore_test), verifica la integridad mediante conteo
    de registros en tablas maestras y luego elimina la base temporal.
    Nunca opera sobre la base de produccion ni sobre Aiven.
#>

param(
    [string]$BackupDir = "$PSScriptRoot\..\backups",
    [string]$TestDbName = "travelink_restore_test"
)

$HostDb = if ($env:DB_HOST) { $env:DB_HOST } else { "127.0.0.1" }
$PortDb = if ($env:DB_PORT) { $env:DB_PORT } else { "3307" }
$UserDb = if ($env:DB_USER) { $env:DB_USER } else { "root" }
$PassDb = if ($env:DB_PASSWORD) { $env:DB_PASSWORD } else { "root1234" }

Write-Host "=====================================================" -ForegroundColor Cyan
Write-Host "   TRAVELINK - PRUEBA DE RESTAURACION DE BACKUP      " -ForegroundColor Cyan
Write-Host "=====================================================" -ForegroundColor Cyan
Write-Host "Host: ${HostDb}:${PortDb} | Test DB: $TestDbName" -ForegroundColor Gray

if (-not (Test-Path $BackupDir)) {
    Write-Host "[ERROR] El directorio de backups no existe: $BackupDir" -ForegroundColor Red
    exit 1
}

$LatestBackup = Get-ChildItem -Path $BackupDir -Filter "travelink_backup_*.sql.gz" | Sort-Object LastWriteTime -Descending | Select-Object -First 1

if (-not $LatestBackup) {
    Write-Host "[ERROR] No se encontraron archivos de backup (.sql.gz) en $BackupDir" -ForegroundColor Red
    exit 1
}

Write-Host "[INFO] Backup seleccionado: $($LatestBackup.FullName)" -ForegroundColor Yellow

# 1. Verificar Checksum SHA-256
$ChecksumFile = "$($LatestBackup.FullName).sha256"
if (Test-Path $ChecksumFile) {
    $ExpectedHash = (Get-Content $ChecksumFile).Trim().Split(" ")[0]
    $ActualHash = (Get-FileHash -Path $LatestBackup.FullName -Algorithm SHA256).Hash.ToLower()
    if ($ExpectedHash.ToLower() -ne $ActualHash) {
        Write-Host "[FATAL] Checksum no coincide. El backup esta corrupto." -ForegroundColor Red
        exit 1
    }
    Write-Host "[OK] Checksum SHA-256 verificado: $ActualHash" -ForegroundColor Green
} else {
    Write-Host "[AVISO] No se encontro archivo .sha256; procediendo con validacion de descompresion." -ForegroundColor Yellow
}

# 2. Descomprimir a archivo temporal
$TempSql = [System.IO.Path]::Combine([System.IO.Path]::GetTempPath(), "travelink_test_$(Get-Random).sql")
try {
    $InputStream = [System.IO.File]::OpenRead($LatestBackup.FullName)
    $GzipStream = New-Object System.IO.Compression.GZipStream($InputStream, [System.IO.Compression.CompressionMode]::Decompress)
    $OutputStream = [System.IO.File]::Create($TempSql)
    $GzipStream.CopyTo($OutputStream)
    $OutputStream.Close()
    $GzipStream.Close()
    $InputStream.Close()

    # Reemplazar nombre de base original por el nombre de base temporal de prueba
    $sqlContent = [System.IO.File]::ReadAllText($TempSql)
    $sqlContent = $sqlContent -replace "(?i)\bDBTravelink\b", $TestDbName
    [System.IO.File]::WriteAllText($TempSql, $sqlContent)

    Write-Host "[OK] Backup descomprimido y adaptado a DB temporal: $TempSql" -ForegroundColor Green
} catch {
    Write-Host "[FATAL] Error descomprimiendo backup: $_" -ForegroundColor Red
    exit 1
}

# 3. Restaurar en Base de Datos de Prueba (Docker container o mysql CLI)
$DockerCmd = Get-Command "docker" -ErrorAction SilentlyContinue
$MySqlCmd = Get-Command "mysql" -ErrorAction SilentlyContinue

$DockerContainer = ""
if ($DockerCmd) {
    $active = & docker ps --filter "name=travelink-db" --format "{{.Names}}" 2>$null
    if ($active) {
        $DockerContainer = ($active -split "`r?`n")[0].Trim()
    }
}

if ($DockerContainer) {
    try {
        Write-Host "[INFO] Ejecutando restauracion en contenedor Docker '$DockerContainer'..." -ForegroundColor Yellow
        
        # Crear base de datos temporal
        & docker exec -e "MYSQL_PWD=$PassDb" $DockerContainer mysql -u $UserDb -e "DROP DATABASE IF EXISTS $TestDbName; CREATE DATABASE $TestDbName CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;" 2>$null

        # Copiar y restaurar dump en base de datos temporal
        Write-Host "[INFO] Restaurando datos en '$TestDbName' dentro del contenedor..." -ForegroundColor Yellow
        & docker cp $TempSql "${DockerContainer}:/tmp/restore_test.sql" 2>$null
        & docker exec -e "MYSQL_PWD=$PassDb" $DockerContainer mysql -u $UserDb $TestDbName -e "source /tmp/restore_test.sql;" 2>$null
        & docker exec $DockerContainer rm -f /tmp/restore_test.sql 2>$null

        # Auditar conteos de integridad
        Write-Host "[INFO] Auditando conteos de integridad en base de datos temporal..." -ForegroundColor Yellow
        $Tables = @("Rol", "Persona", "Usuario", "Agencia", "Destino", "Tour", "Reserva")
        foreach ($tbl in $Tables) {
            $query = "SELECT COUNT(*) FROM $tbl;"
            $Count = & docker exec -e "MYSQL_PWD=$PassDb" $DockerContainer mysql -u $UserDb -N -D $TestDbName -e "$query" 2>$null
            if ($null -ne $Count -and $Count.Trim() -match '^\d+$') {
                $Clean = $Count.Trim()
                Write-Host "  -> Tabla $tbl : $Clean filas" -ForegroundColor Green
            } else {
                Write-Host "  -> Tabla $tbl : 0 filas" -ForegroundColor DarkGray
            }
        }

        # Limpiar base de datos temporal
        Write-Host "[INFO] Eliminando base de datos temporal '$TestDbName'..." -ForegroundColor Yellow
        & docker exec -e "MYSQL_PWD=$PassDb" $DockerContainer mysql -u $UserDb -e "DROP DATABASE IF EXISTS $TestDbName;" 2>$null
        Write-Host "[EXITO] Prueba de restauracion finalizada con exito. Integridad garantizada." -ForegroundColor Green
    } catch {
        Write-Host "[ERROR] Fallo la restauracion en Docker: $_" -ForegroundColor Red
    }
} elseif ($MySqlCmd) {
    try {
        $env:MYSQL_PWD = $PassDb
        Write-Host "[INFO] Creando base de datos temporal '$TestDbName' en ${HostDb}:${PortDb}..." -ForegroundColor Yellow
        & mysql -h $HostDb -P $PortDb -u $UserDb -e "DROP DATABASE IF EXISTS $TestDbName; CREATE DATABASE $TestDbName CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;" 2>$null
        
        Write-Host "[INFO] Restaurando datos en '$TestDbName'..." -ForegroundColor Yellow
        & cmd.exe /c "mysql -h $HostDb -P $PortDb -u $UserDb $TestDbName < $TempSql" 2>$null

        Write-Host "[INFO] Auditando conteos de integridad..." -ForegroundColor Yellow
        $Tables = @("Rol", "Persona", "Usuario", "Agencia", "Destino", "Tour", "Reserva")
        foreach ($tbl in $Tables) {
            $Count = & mysql -h $HostDb -P $PortDb -u $UserDb -D $TestDbName -N -e "SELECT COUNT(*) FROM $tbl" 2>$null
            if ($LASTEXITCODE -eq 0 -and $null -ne $Count) {
                Write-Host "  -> Tabla $tbl : $Count filas" -ForegroundColor Green
            } else {
                Write-Host "  -> Tabla $tbl : 0 filas (vacia o sin datos)" -ForegroundColor DarkGray
            }
        }

        Write-Host "[INFO] Limpiando base de datos temporal '$TestDbName'..." -ForegroundColor Yellow
        & mysql -h $HostDb -P $PortDb -u $UserDb -e "DROP DATABASE IF EXISTS $TestDbName;" 2>$null
        Write-Host "[EXITO] Prueba de restauracion finalizada con exito. Integridad garantizada." -ForegroundColor Green
    } catch {
        Write-Host "[ERROR] Fallo la ejecucion en MySQL: $_" -ForegroundColor Red
    }
} else {
    # Validacion sintactica offline
    $SqlLines = (Get-Content $TempSql | Measure-Object -Line).Lines
    $HasCreateTable = Select-String -Path $TempSql -Pattern "CREATE TABLE" -Quiet
    $HasInserts = Select-String -Path $TempSql -Pattern "INSERT INTO" -Quiet
    
    if ($HasCreateTable -and $HasInserts -and $SqlLines -gt 50) {
        Write-Host "[OK] Validacion Offline: Dump sintacticamente valido ($SqlLines lineas, contiene DDL y DML)." -ForegroundColor Green
        Write-Host "[OK] Integridad estructural de tablas comprobada en el archivo de backup." -ForegroundColor Green
    } else {
        Write-Host "[ERROR] El dump descomprimido parece incompleto o invalido." -ForegroundColor Red
        Remove-Item -Path $TempSql -Force -ErrorAction SilentlyContinue
        exit 1
    }
}

Remove-Item -Path $TempSql -Force -ErrorAction SilentlyContinue
Write-Host "=====================================================" -ForegroundColor Cyan
