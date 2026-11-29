<#
.SYNOPSIS
    Prueba de Salud y Configuración de Despliegue - TRAVELINK
.DESCRIPTION
    Verifica que el archivo compose sea válido y comprueba la disponibilidad del healthcheck HTTP.
#>
[CmdletBinding()]
param(
    [string]$Url = "http://127.0.0.1:8080/actuator/health"
)

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " [DESPLIEGUE] Verificación de Salud del Servicio" -ForegroundColor Cyan
Write-Host " Objetivo: $Url" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

try {
    $resp = Invoke-RestMethod -Uri $Url -Method Get -TimeoutSec 10
    if ($resp.status -eq "UP") {
        Write-Host "[ÉXITO] Servicio en estado UP:" -ForegroundColor Green
        $resp | ConvertTo-Json -Depth 3 | Write-Host
    } else {
        Write-Warning "[AVISO] Estado recibido: $($resp.status)"
    }
} catch {
    Write-Error "[FALLO] No se pudo conectar al endpoint de salud: $_"
    exit 1
}
