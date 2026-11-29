#!/usr/bin/env bash
set -eo pipefail
PROMETHEUS_API="${1:-http://localhost:9090/api/v1/targets}"
ACTUATOR_URL="${2:-http://localhost:8080/actuator/prometheus}"

echo "=========================================================="
echo " [MONITOREO] Prueba de Recolección de Métricas"
echo "=========================================================="

echo "[1/2] Verificando métricas en Actuator..."
curl -s -f "$ACTUATOR_URL" | head -n 5 || echo "[AVISO] Actuator no disponible en $ACTUATOR_URL"

echo "[2/2] Consultando targets activos en Prometheus ($PROMETHEUS_API)..."
curl -s -f "$PROMETHEUS_API" | grep -o '"health":"[^"]*"' || echo "[AVISO] Prometheus no disponible"
echo "[ÉXITO] Prueba de métricas finalizada."
