#!/bin/bash
# Build libflootychat.so against the model's llama.cpp (same commit) and the
# matching source tree (for common/ headers). Run where FlootyLlamaCpp's
# gen/extracted/<arch>/<os>/lib exists.
set -e
LIBD="${1:?usage: build_flootychat.sh <libdir> <llamacpp-src>}"
SRC="${2:?usage: build_flootychat.sh <libdir> <llamacpp-src>}"
HERE="$(cd "$(dirname "$0")" && pwd)"
g++ -O2 -fPIC -shared -std=c++17 \
  -I "$SRC/common" -I "$SRC/include" -I "$SRC/ggml/include" -I "$SRC/vendor" \
  "$HERE/flooty_chat.cpp" -o "$LIBD/libflootychat.so" \
  -L "$LIBD" -lllama-common -lllama -lggml -lggml-base -Wl,-rpath,"$LIBD"
echo "built $LIBD/libflootychat.so"
