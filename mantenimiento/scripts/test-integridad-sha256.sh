#!/usr/bin/env bash
set -eo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="${1:-$SCRIPT_DIR/../backups}"

echo "=========================================================="
echo " [MANTENIMIENTO] Verificación de Integridad SHA-256"
echo "=========================================================="

cd "$BACKUP_DIR"
for sha in *.sha256; do
    if [ -f "$sha" ]; then
        sha256sum -c "$sha" || sha256sum --check "$sha"
    fi
done
echo "[ÉXITO] Verificación de integridad completada."
