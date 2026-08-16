#!/usr/bin/env bash
# Idempotent Cloud Agent setup for ReachyConvoMate.
# Installs the system libraries needed to build reachy-mini's transitive
# native dependencies (pygobject/pycairo) plus ffmpeg (Whisper), then syncs
# the pinned Python environment (core + dev tooling) from uv.lock.
set -euo pipefail

# ---------------------------------------------------------------------------
# 1. System packages
#    - libcairo2-dev / libgirepository1.0-dev / gobject-introspection / pkg-config
#      / python3-dev / build-essential: required to build pygobject + pycairo,
#      pulled in transitively by reachy-mini.
#    - ffmpeg: required by openai-whisper for audio decoding (receptionist mode).
# ---------------------------------------------------------------------------
APT_PACKAGES=(
  libcairo2-dev
  libgirepository1.0-dev
  gobject-introspection
  pkg-config
  python3-dev
  build-essential
  ffmpeg
)

if command -v apt-get >/dev/null 2>&1; then
  if [ "$(id -u)" -eq 0 ]; then SUDO=""; else SUDO="sudo"; fi
  $SUDO apt-get update -qq
  $SUDO DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends "${APT_PACKAGES[@]}"
fi

# ---------------------------------------------------------------------------
# 2. uv package manager (idempotent; skipped when already present)
# ---------------------------------------------------------------------------
if ! command -v uv >/dev/null 2>&1; then
  curl -LsSf https://astral.sh/uv/install.sh | sh
fi
export PATH="$HOME/.local/bin:$PATH"

# ---------------------------------------------------------------------------
# 3. Python dependencies (core + dev group) from the lockfile.
#    Creates/updates the project virtualenv at ./.venv.
# ---------------------------------------------------------------------------
uv sync --group dev

echo "ReachyConvoMate environment ready. Run tools with: uv run <cmd> (e.g. uv run pytest)."
