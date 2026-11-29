<#
.SYNOPSIS
    Prueba de Ingesta y Consulta LogQL en Grafana Loki - TRAVELINK
.DESCRIPTION
    Realiza una consulta a la API de Loki para certificar que el motor de logs responde correctamente.
#>
[CmdletBinding()]
param(
    [string]$LokiUrl = "http://localhost:3100/loki/api/v1/query"
)

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " [MONITOREO] Prueba de Consulta LogQL a Loki" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

$Query = '{filename=~".*travelink.*"}'
$Uri = "$LokiUrl`?query=" + [System.Uri]::EscapeDataString($Query)

try {
    $resp = Invoke-RestMethod -Uri $Uri -Method Get -TimeoutSec 5
    if ($resp.status -eq "success") {
        Write-Host "[ÉXITO] Loki respondió exitosamente a la consulta LogQL:" -ForegroundColor Green
        Write-Host "  -> ResultType: $($resp.data.resultType)"
        Write-Host "  -> ExecTime: $($resp.data.stats.summary.execTime) s"
    } else {
        Write-Warning "[AVISO] Estado recibido: $($resp.status)"
    }
} catch {
    Write-Error "[FALLO] No se pudo conectar a la API de Loki: $_"
    exit 1
}
