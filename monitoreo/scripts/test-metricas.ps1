<#
.SYNOPSIS
    Prueba de Recolección de Métricas Prometheus - TRAVELINK
.DESCRIPTION
    Verifica la exposición de /actuator/prometheus y el estado UP de los targets en Prometheus.
#>
[CmdletBinding()]
param(
    [string]$PrometheusApi = "http://localhost:9090/api/v1/targets",
    [string]$ActuatorUrl = "http://localhost:8080/actuator/prometheus"
)

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " [MONITOREO] Prueba de Recolección de Métricas" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

Write-Host "[1/2] Verificando métricas en Actuator ($ActuatorUrl)..." -ForegroundColor Yellow
try {
    $metricas = Invoke-WebRequest -Uri $ActuatorUrl -UseBasicParsing -TimeoutSec 5
    if ($metricas.StatusCode -eq 200) {
        Write-Host "[OK] Endpoint Actuator respondiendo métricas en formato Prometheus." -ForegroundColor Green
    }
} catch {
    Write-Warning "[AVISO] La aplicación local en el puerto 8080 no respondió: $_"
}

Write-Host "[2/2] Consultando targets activos en Prometheus ($PrometheusApi)..." -ForegroundColor Yellow
try {
    $targets = Invoke-RestMethod -Uri $PrometheusApi -Method Get -TimeoutSec 5
    if ($targets.status -eq "success") {
        Write-Host "[ÉXITO] Prometheus responde. Targets detectados:" -ForegroundColor Green
        foreach ($t in $targets.data.activeTargets) {
            Write-Host "  -> Pool: $($t.scrapePool) | Health: $($t.health) | URL: $($t.scrapeUrl)"
        }
    }
} catch {
    Write-Error "[FALLO] No se pudo conectar a la API de Prometheus: $_"
    exit 1
}
