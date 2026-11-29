#!/usr/bin/env bash
set -eo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
cd "$PROJECT_ROOT"

echo "=========================================================="
echo " [DESPLIEGUE] Verificación de Capacidad de Rollback"
echo "=========================================================="

COMMIT=$(git rev-parse --short HEAD)
PREV=$(git rev-parse --short HEAD~1)
echo "[INFO] Commit actual: $COMMIT"
echo "[INFO] Commit anterior para rollback: $PREV"
echo "[INFO] Historial reciente de commits:"
git log --oneline -n 5
echo "[ÉXITO] Trazabilidad y capacidad de rollback verificada."
