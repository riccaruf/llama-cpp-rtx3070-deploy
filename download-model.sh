#!/usr/bin/env bash
# Scarica il modello .gguf del profilo attivo (se non già presente)
# Uso: deploy/download-model.sh [dev|target]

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

cd "$ROOT_DIR"

if [[ -f "$MODEL_PATH" ]]; then
    echo "Modello già presente: $MODEL_PATH"
    exit 0
fi

mkdir -p "$(dirname "$MODEL_PATH")"
echo "Scarico modello profilo '$PROFILE': $MODEL_URL"
curl -L --fail -o "$MODEL_PATH.tmp" "$MODEL_URL"
mv "$MODEL_PATH.tmp" "$MODEL_PATH"
echo "Salvato in $MODEL_PATH"
