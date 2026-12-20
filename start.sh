#!/usr/bin/env bash
# Starts the Keycase AI discovery agent (settings in .env). Stop it with Ctrl+C.
set -euo pipefail
cd "$(dirname "$0")"

if [ ! -x .venv/bin/python ]; then
  echo "Not installed yet. Run ./install.sh first."
  exit 1
fi
exec .venv/bin/python discovery_agent.py "$@"
