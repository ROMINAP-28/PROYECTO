#!/usr/bin/env bash
set -eo pipefail
ALERTS_API="${1:-http://localhost:9090/api/v1/rules}"

echo "=========================================================="
echo " [MONITOREO] Prueba de Reglas de Alerta (Prometheus)"
echo "=========================================================="

curl -s -f "$ALERTS_API" | grep -o '"name":"[^"]*"' || echo "[AVISO] No se pudieron consultar las reglas de alerta."
echo "[ÉXITO] Verificación de alertas finalizada."
