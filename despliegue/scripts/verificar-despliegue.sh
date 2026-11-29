#!/usr/bin/env bash
set -eo pipefail
URL="${1:-http://127.0.0.1:8080/actuator/health}"

echo "=========================================================="
echo " [DESPLIEGUE] Verificación de Salud del Servicio ($URL)"
echo "=========================================================="

HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "$URL" || true)
if [ "$HTTP_CODE" -eq 200 ]; then
    echo "[ÉXITO] Servicio respondiendo HTTP 200 OK."
    curl -s "$URL"
    echo ""
else
    echo "[FALLO] Servicio respondió con código HTTP: $HTTP_CODE" >&2
    exit 1
fi
