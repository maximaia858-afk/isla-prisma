#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(cat VERSION)
python3 -m py_compile tools/mundo.py tests/lugar.py
luau-compile --null src/*/*.lua tests/*.luau
luau tests/reglas.luau
if [[ -e tests/fases.luau ]]; then luau tests/fases.luau; fi
for ((v=4; v<=version; v++)); do
    python3 tools/mundo.py "$v"
    python3 tests/lugar.py "$v"
    if command -v lune >/dev/null; then
        lune run tests/lector.luau "$v"
        lune run tests/partida.luau "$v"
    fi
done
if [[ -e tools/audio.py ]]; then python3 tools/audio.py; fi
