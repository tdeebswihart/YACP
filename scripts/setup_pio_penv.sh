#!/usr/bin/env bash
# One-time setup for local builds. Run inside the project environment (nix develop, direnv, or
# `uv run`). Mirrors the "Pin the nested framework builder core" step in CI.
set -euo pipefail

cd "$(dirname "$0")/.."

core_dir="${PLATFORMIO_CORE_DIR:-$HOME/.platformio}"
penv="$core_dir/penv"

python scripts/check_yacp_source.py --register
pio pkg install -e x4pro

# The pioarduino platform creates this venv lazily on the first build, so it may not exist yet.
# Create it from the interpreter running pio, as the platform does; the platform recreates the
# penv when its Python minor version differs from pio's, which would drop the pins below.
if [[ ! -x "$penv/bin/python" ]]; then
  uv venv --python "$(python -c 'import sys; print(sys.executable)')" "$penv"
fi
uv pip install --python "$penv/bin/python" \
  "pioarduino==6.1.19" "freetype-py==2.5.1" "fonttools==4.61.1" \
  "Pillow==12.1.0" "PyYAML==6.0.3"
"$penv/bin/pio" --version
