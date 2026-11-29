#!/usr/bin/env bash
set -eo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
cd "$PROJECT_ROOT"

echo "=========================================================="
echo " [DESPLIEGUE] Verificación de Build y Empaquetado Maven"
echo "=========================================================="

./mvnw clean package -DskipTests

JAR_PATH="$PROJECT_ROOT/target/travelink-1.0.0.jar"
if [ -f "$JAR_PATH" ]; then
    echo "[ÉXITO] Artefacto generado exitosamente en $JAR_PATH"
else
    echo "[FALLO] El archivo JAR no fue encontrado." >&2
    exit 1
fi
