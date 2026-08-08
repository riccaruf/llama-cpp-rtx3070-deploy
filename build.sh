#!/usr/bin/env bash
# Build llama.cpp secondo il profilo scelto (dev = CPU-only, target = CUDA)
# Uso: deploy/build.sh [dev|target]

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

BUILD_DIR="$ROOT_DIR/build-$PROFILE"

echo "== Build profilo: $PROFILE (CUDA=$USE_CUDA) -> $BUILD_DIR =="

cmake -B "$BUILD_DIR" -S "$ROOT_DIR" \
    -DGGML_CUDA="$USE_CUDA" \
    -DCMAKE_BUILD_TYPE=Release

cmake --build "$BUILD_DIR" --config Release -j"$(nproc)"

echo "== Build completata: $BUILD_DIR/bin =="
