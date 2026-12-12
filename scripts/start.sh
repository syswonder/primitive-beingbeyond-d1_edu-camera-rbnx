#!/usr/bin/env bash
set -euo pipefail
PKG_ROOT="${RBNX_PACKAGE_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
PYTHON="${D1_CAMERA_PYTHON:-$HOME/miniconda3/envs/d1_edu_env/bin/python3}"
RBNX="${RBNX_BIN:-$HOME/.cargo/bin/rbnx}"
[[ -x "$PYTHON" && -x "$RBNX" ]] || { echo "Set D1_CAMERA_PYTHON and RBNX_BIN to installed executables" >&2; exit 1; }
export PATH="$(dirname "$PYTHON"):$(dirname "$RBNX"):$PATH"
export PYTHONPATH="$($RBNX path robonix-api):$PKG_ROOT:${PYTHONPATH:-}"
cd "$PKG_ROOT"
exec "$PYTHON" -m d1_camera.main
