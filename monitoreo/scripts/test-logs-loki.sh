#!/usr/bin/env bash
set -eo pipefail
LOKI_URL="${1:-http://localhost:3100/loki/api/v1/query}"

echo "=========================================================="
echo " [MONITOREO] Prueba de Consulta LogQL a Loki"
echo "=========================================================="

curl -G -s "$LOKI_URL" --data-urlencode 'query={filename=~".*travelink.*"}' | grep -o '"status":"[^"]*"' || echo "[AVISO] Loki no respondió"
echo "[ÉXITO] Verificación de consulta LogQL finalizada."
