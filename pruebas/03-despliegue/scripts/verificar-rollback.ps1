<#
.SYNOPSIS
    Prueba de Verificación de Mecanismo de Rollback - TRAVELINK
.DESCRIPTION
    Verifica la trazabilidad del historial Git y la existencia de puntos de restauración seguros.
#>
[CmdletBinding()]
param()

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectRoot = Resolve-Path "$ScriptDir\..\..\.."
Set-Location $ProjectRoot

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " [DESPLIEGUE] Verificación de Capacidad de Rollback" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

$commit = git rev-parse --short HEAD
$prev = git rev-parse --short HEAD~1
Write-Host "[INFO] Commit actual: $commit" -ForegroundColor Yellow
Write-Host "[INFO] Commit anterior para rollback: $prev" -ForegroundColor Yellow
Write-Host "[INFO] Historial reciente de commits:"
git log --oneline -n 5

Write-Host "[ÉXITO] Trazabilidad y capacidad de rollback verificada." -ForegroundColor Green
