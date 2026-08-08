#!/usr/bin/env bash
# Avvia llama-server (API OpenAI-compatible) secondo il profilo scelto
# Uso: deploy/run-server.sh [dev|target]

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROFILE="${1:-dev}"
PROFILE_FILE="$ROOT_DIR/deploy/profiles/$PROFILE.env"

if [[ ! -f "$PROFILE_FILE" ]]; then
    echo "Profilo '$PROFILE' non trovato in $PROFILE_FILE" >&2
    exit 1
fi

# shellcheck disable=SC1090
source "$PROFILE_FILE"

BIN="$ROOT_DIR/build-$PROFILE/bin/llama-server"
if [[ ! -x "$BIN" ]]; then
    echo "Binario non trovato: $BIN — esegui prima deploy/build.sh $PROFILE" >&2
    exit 1
fi

if [[ ! -f "$MODEL_PATH" ]]; then
    echo "Modello non trovato: $MODEL_PATH — esegui prima deploy/download-model.sh $PROFILE" >&2
    exit 1
fi

ARGS=(
    -m "$MODEL_PATH"
    --n-gpu-layers "$NGL"
    --ctx-size "$CTX_SIZE"
    --threads "$THREADS"
    --host "$HOST"
    --port "$PORT"
)

[[ "$FLASH_ATTN" == "true" ]] && ARGS+=(--flash-attn on)
[[ "$MLOCK" == "true" ]] && ARGS+=(--mlock)

echo "== Avvio llama-server (profilo: $PROFILE) su http://$HOST:$PORT =="
echo "${ARGS[@]}"
exec "$BIN" "${ARGS[@]}"
