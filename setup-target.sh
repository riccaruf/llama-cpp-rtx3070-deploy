#!/usr/bin/env bash
# Setup completo sulla macchina target (RTX 3070 8GB + 40GB RAM):
# build con CUDA (se serve) + download modello + avvio server API
# Uso: deploy/setup-target.sh [--rebuild]

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROFILE=target
REBUILD=false
[[ "${1:-}" == "--rebuild" ]] && REBUILD=true

echo "== Preflight: verifica GPU/driver =="
if ! command -v nvidia-smi >/dev/null 2>&1; then
    echo "ATTENZIONE: nvidia-smi non trovato. Driver NVIDIA installato?" >&2
else
    nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv
fi

BIN="$ROOT_DIR/build-$PROFILE/bin/llama-server"

if [[ "$REBUILD" == true || ! -x "$BIN" ]]; then
    echo "== [1/3] Build (CUDA) =="
    "$ROOT_DIR/deploy/build.sh" "$PROFILE"
else
    echo "== [1/3] Build gia' presente in build-$PROFILE/, salto (usa --rebuild per ricompilare) =="
fi

echo "== [2/3] Download modello (se non presente) =="
"$ROOT_DIR/deploy/download-model.sh" "$PROFILE"

echo "== [3/3] Avvio server API =="
exec "$ROOT_DIR/deploy/run-server.sh" "$PROFILE"
