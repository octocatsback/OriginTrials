#!/usr/bin/env bash
# Idempotent setup for the Origin Trials documentation site.
#
# Provides:
#   * Bikeshed (in an isolated venv, exposed on PATH) to build archive/index.bs
#   * Python's http.server (stdlib) is used by the preview terminal
set -euo pipefail

# Ubuntu 24.04 ships Python without the venv module; install it once.
if ! dpkg -s python3.12-venv >/dev/null 2>&1; then
  sudo apt-get update -qq
  sudo apt-get install -y -qq python3.12-venv
fi

# Keep Bikeshed and its deps out of system site-packages (PEP 668).
VENV="$HOME/.venvs/bikeshed"
if [ ! -x "$VENV/bin/bikeshed" ]; then
  python3 -m venv "$VENV"
  "$VENV/bin/pip" install --quiet --upgrade pip
  "$VENV/bin/pip" install --quiet bikeshed
fi

# Expose `bikeshed` on PATH (/usr/local/bin is on PATH for all users).
sudo ln -sf "$VENV/bin/bikeshed" /usr/local/bin/bikeshed

# Fetch/refresh Bikeshed's cross-reference data used when building the spec.
# Incremental after the first run, so this stays fast on repeat installs.
bikeshed update

echo "Environment ready. Build the spec with: bikeshed spec archive/index.bs"
