<#
.SYNOPSIS
    Prueba de Verificación de Reglas de Alerta en Prometheus - TRAVELINK
.DESCRIPTION
    Inspecciona las reglas de alerta configuradas en Prometheus y su estado de evaluación.
#>
[CmdletBinding()]
param(
    [string]$AlertsApi = "http://localhost:9090/api/v1/rules"
)

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " [MONITOREO] Prueba de Reglas de Alerta (Prometheus)" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

try {
    $rules = Invoke-RestMethod -Uri $AlertsApi -Method Get -TimeoutSec 5
    if ($rules.status -eq "success") {
        Write-Host "[ÉXITO] Reglas de alerta cargadas en Prometheus:" -ForegroundColor Green
        foreach ($group in $rules.data.groups) {
            foreach ($rule in $group.rules) {
                Write-Host "  -> Alerta: $($rule.name) | Estado: $($rule.state) | Query: $($rule.query)"
            }
        }
    }
} catch {
    Write-Error "[FALLO] No se pudo conectar a la API de reglas de Prometheus: $_"
    exit 1
}
