#!/usr/bin/env bash
# pre-draft.md -> MANUSCRIPT/ (rxiv-maker sources) -> pre-draft.pdf (two-column, no overflow)
set -euo pipefail
cd "$(dirname "$0")/.."
PY=/home/enrique/.local/share/uv/tools/rxiv-maker/bin/python
$PY typeset/prepare_manuscript.py
$PY typeset/build_rxiv.py
