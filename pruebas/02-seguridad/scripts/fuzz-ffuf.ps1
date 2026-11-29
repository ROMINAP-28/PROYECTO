# ==============================================================================
# ¿QUÉ HACE ESTE SCRIPT? (EN 1 LÍNEA):
# Ejecuta fuzzing masivo de rutas con FFUF para descubrir endpoints ocultos y verificar que los accesos privados devuelvan 401/403.
# USO RÁPIDO: .\fuzz-ffuf.ps1
# ==============================================================================
<#
.SYNOPSIS
    Ejecuta fuzzing de endpoints con ffuf contra http://127.0.0.1:8080/api/FUZZ.
.DESCRIPTION
    Inspecciona rutas descubribles, códigos 200, 401, 403 y anomalías 500.
    Guarda los resultados en pruebas/evidencias/seguridad/ffuf/ffuf-result.json.
#>

[CmdletBinding()]
param (
    [string]$TargetHost = "127.0.0.1",
    [int]$Port = 8080
)

# ==========================================
# GUARD DE SEGURIDAD ESTRICTA (SOLO LOCAL)
# ==========================================
$ALLOWED_HOSTS = @("localhost", "127.0.0.1", "host.docker.internal", "app")
if ($TargetHost -match "aivencloud" -or ($ALLOWED_HOSTS -notcontains $TargetHost)) {
    Write-Error "[ALERTA DE SEGURIDAD] Operación abortada: el objetivo '$TargetHost' no está autorizado o apunta a un servicio remoto."
    exit 1
}

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectRoot = Resolve-Path "$ScriptDir\..\..\.."
$OutDir = "$ProjectRoot\pruebas/evidencias/seguridad/ffuf"
if (-not (Test-Path $OutDir)) {
    New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
}

$OutputFile = "$OutDir\ffuf-result.json"
$Wordlist = "$ProjectRoot\pruebas\02-seguridad\wordlists\api-endpoints.lst"
$TargetUrl = "http://${TargetHost}:${Port}/api/FUZZ"

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " [FUZZING] Escaneo con ffuf - TRAVELINK" -ForegroundColor Cyan
Write-Host " Objetivo: $TargetUrl" -ForegroundColor Cyan
Write-Host " Diccionario: $Wordlist" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

$FfufCmd = Get-Command ffuf -ErrorAction SilentlyContinue

if ($FfufCmd) {
    Write-Host "[INFO] Ejecutando ffuf..." -ForegroundColor Yellow
    & ffuf -u $TargetUrl -w $Wordlist -mc 200,401,403,500 -o $OutputFile -of json
    Write-Host "[ÉXITO] Resultados guardados en $OutputFile" -ForegroundColor Green
} else {
    Write-Host "[AVISO] ffuf no se encuentra instalado en el PATH del sistema." -ForegroundColor Yellow

    # Probar si está en WSL
    $WslCmd = Get-Command wsl -ErrorAction SilentlyContinue
    if ($WslCmd) {
        $WslFfuf = wsl which ffuf 2>$null
        if ($WslFfuf) {
            Write-Host "[INFO] Ejecutando ffuf a través de WSL..." -ForegroundColor Green
            $LinuxWordlist = wsl wslpath -a ($Wordlist -replace '\\', '/')
            $LinuxOut = wsl wslpath -a ($OutputFile -replace '\\', '/')
            wsl ffuf -u "http://127.0.0.1:$Port/api/FUZZ" -w $LinuxWordlist -mc 200,401,403,500 -o $LinuxOut -of json
            Write-Host "[ÉXITO] Resultados generados mediante WSL en $OutputFile" -ForegroundColor Green
            exit 0
        }
    }

    Write-Host "[INFO] Ejecutando escaneo y fuzzing nativo de endpoints..." -ForegroundColor Yellow
    $Endpoints = Get-Content $Wordlist | Where-Object { $_ -and -not $_.StartsWith("#") }
    $Results = @()

    foreach ($ep in $Endpoints) {
        $ep = $ep.Trim()
        $url = "http://${TargetHost}:${Port}/api/$ep"
        try {
            $req = [System.Net.HttpWebRequest]::Create($url)
            $req.Method = "GET"
            $req.Timeout = 3000
            $req.UserAgent = "Fuzzing-Client/1.0"
            $resp = $req.GetResponse()
            $statusCode = [int]$resp.StatusCode
            $resp.Close()
        } catch [System.Net.WebException] {
            if ($_.Response) {
                $statusCode = [int]$_.Response.StatusCode
                $_.Response.Close()
            } else {
                $statusCode = 0
            }
        } catch {
            $statusCode = 0
        }

        $statusColor = switch ($statusCode) {
            200 { "Green" }
            401 { "Yellow" }
            403 { "DarkYellow" }
            404 { "DarkGray" }
            default { "Red" }
        }
        Write-Host "  -> [HTTP $statusCode] $url" -ForegroundColor $statusColor
        $Results += [PSCustomObject]@{
            input = $ep
            url = $url
            status = $statusCode
            timestamp = (Get-Date -Format "o")
        }
    }

    $JsonData = @{
        results = $Results
        total = $Results.Count
        target = $TargetUrl
    } | ConvertTo-Json -Depth 4

    Set-Content -Path $OutputFile -Value $JsonData -Encoding utf8
    Write-Host ""
    Write-Host "[ÉXITO] Fuzzing completado ($($Results.Count) endpoints evaluados). Reporte guardado en:" -ForegroundColor Green
    Write-Host "  $OutputFile" -ForegroundColor Green
}

