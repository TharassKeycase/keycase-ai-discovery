#!/usr/bin/env bash
# Installs everything for the Keycase AI discovery agent (macOS, Linux):
# a Python environment in .venv, the Keycase SDK with discovery support, and the Chromium browser.
#
#   ./install.sh
#
# Safe to run again: it updates what is there.
set -euo pipefail
cd "$(dirname "$0")"

SDK_SPEC="keycase-agent-sdk[discovery]>=0.2.0b8"

say() { printf '\n\033[1m%s\033[0m\n' "$*"; }

say "1/4 Looking for Python 3.10 or newer"
PYTHON=""
for candidate in python3.13 python3.12 python3.11 python3.10 python3 python; do
  if command -v "$candidate" >/dev/null 2>&1 &&
     "$candidate" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)' 2>/dev/null; then
    PYTHON="$candidate"; break
  fi
done
if [ -z "$PYTHON" ]; then
  echo "Python 3.10 or newer was not found."
  echo "  macOS:          brew install python@3.12   (or download it from https://www.python.org/downloads/)"
  echo "  Ubuntu/Debian:  sudo apt install python3 python3-venv"
  exit 1
fi
echo "Using $("$PYTHON" --version) ($(command -v "$PYTHON"))"

say "2/4 Creating the Python environment in .venv"
if [ ! -x .venv/bin/python ]; then
  if ! "$PYTHON" -m venv .venv; then
    echo "Could not create .venv. On Ubuntu/Debian: sudo apt install python3-venv, then run ./install.sh again."
    exit 1
  fi
fi
.venv/bin/python -m pip install --quiet --upgrade pip

say "3/4 Installing the Keycase SDK with discovery support"
if ! .venv/bin/python -m pip install --quiet --upgrade "$SDK_SPEC"; then
  echo "Could not download the Keycase SDK. Check your internet connection (or proxy) and run ./install.sh again."
  exit 1
fi
.venv/bin/python -c 'import keycase_agent; print("Keycase SDK", keycase_agent.__version__)'

say "4/4 Installing the Chromium browser for Playwright"
if [ "$(uname -s)" = "Linux" ]; then
  if ! .venv/bin/python -m playwright install --with-deps chromium; then
    echo "Installing the browser's system libraries needs sudo. Trying without them:"
    .venv/bin/python -m playwright install chromium
    echo "If the browser does not start later: sudo .venv/bin/python -m playwright install-deps chromium"
  fi
else
  .venv/bin/python -m playwright install chromium
fi

if [ ! -f .env ]; then
  cp .env.example .env
  CREATED_ENV=1
fi

say "Done."
if [ "${CREATED_ENV:-}" = "1" ]; then
  echo "Next: open .env and fill in HTTP_URL and AGENT_TOKEN (see README.md, install step 4)."
else
  echo ".env is already there; your settings were kept."
fi
echo "Then start the agent with: ./start.sh"
