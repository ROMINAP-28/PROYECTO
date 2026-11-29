<#
.SYNOPSIS
    Prueba de Verificación de Compilación y Empaquetado - TRAVELINK
.DESCRIPTION
    Ejecuta el ciclo de empaquetado de Maven y verifica que el artefacto JAR se genere correctamente.
#>
[CmdletBinding()]
param()

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectRoot = Resolve-Path "$ScriptDir\..\..\.."
Set-Location $ProjectRoot

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " [DESPLIEGUE] Verificación de Build y Empaquetado Maven" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

& .\mvnw.cmd clean package -DskipTests
if ($LASTEXITCODE -ne 0) {
    Write-Error "[FALLO] Error en compilación y empaquetado con Maven."
    exit $LASTEXITCODE
}

$JarPath = "$ProjectRoot\target\travelink-1.0.0.jar"
if (Test-Path $JarPath) {
    $Jar = Get-Item $JarPath
    Write-Host "[ÉXITO] Artefacto generado exitosamente: $($Jar.Name) ($([math]::Round($Jar.Length / 1MB, 2)) MB)" -ForegroundColor Green
} else {
    Write-Error "[FALLO] El archivo JAR no fue encontrado en $JarPath."
    exit 1
}
