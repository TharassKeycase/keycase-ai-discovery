#!/usr/bin/env bash
# Runs one AI app discovery.
#
# Your own app (the demo shop, or anything on localhost): full mode, logs in, may create test
# data (and delete its own items with --allow-delete).
#   export KEYCASE_API_TOKEN=...      # project API token, scope "Discover app with AI"
#   export KC_DISCOVER_USERNAME=...   # test user of the app
#   export KC_DISCOVER_PASSWORD=...
#   ./run.sh <project id> [--allow-delete] [--headed]
#
# A public website you do not own (e.g. https://www.hema.nl): read-only (no forms with data,
# no deleting), smaller budget. Logs in with your account when KC_DISCOVER_USERNAME and
# KC_DISCOVER_PASSWORD are set, otherwise public pages only.
#   APP_URL=https://www.hema.nl ./run.sh <project id> [--headed] [--scope "search and product pages"]
#
# Secrets come from your shell only, never from this file.
set -euo pipefail
cd "$(dirname "$0")"

PROJECT="${1:?Usage: ./run.sh <project id> [options]}"
shift

APP_URL="${APP_URL:-https://keycase-demo-web.vercel.app}"
KEYCASE_URL="${KEYCASE_URL:-http://localhost:3000}"

if [ -z "${KEYCASE_API_TOKEN:-}" ]; then echo "Set KEYCASE_API_TOKEN in your shell first (see the top of run.sh)."; exit 2; fi
case "$KEYCASE_API_TOKEN" in
  kc_ci_*) ;;
  *) echo "KEYCASE_API_TOKEN is not a project API token: it must start with kc_ci_ (no quotes or spaces)."
     echo "Create one in project $PROJECT: Executions → Pipelines → API tokens, scope \"Discover app with AI\"."; exit 2 ;;
esac

case "$APP_URL" in
  http://localhost:*|http://127.0.0.1:*|https://keycase-demo-web.vercel.app|https://keycase-demo-web.vercel.app/*)
    MODE="own app"
    for v in KC_DISCOVER_USERNAME KC_DISCOVER_PASSWORD; do
      if [ -z "${!v:-}" ]; then echo "Set $v in your shell first (see the top of run.sh)."; exit 2; fi
    done
    MODE_ARGS=(--allow-create --max-model-calls 60)
    ;;
  https://*)
    MODE="public site, read-only"
    for a in "$@"; do
      case "$a" in
        --allow-create|--allow-delete)
          echo "$a is not allowed on a site you do not own ($APP_URL): it would put test data in their live systems."; exit 2 ;;
      esac
    done
    MODE_ARGS=(--max-model-calls 40 --max-actions 80 --max-pages 20)
    if [ -n "${KC_DISCOVER_USERNAME:-}" ] && [ -n "${KC_DISCOVER_PASSWORD:-}" ]; then
      MODE="public site, read-only, logged in as your account"
    else
      MODE="public site, read-only, not logged in"
      MODE_ARGS+=(--no-login)
    fi
    ;;
  *) echo "APP_URL must be an https:// site or a local app (got $APP_URL)."; exit 2 ;;
esac

echo "Keycase: $KEYCASE_URL (the token must be created here, in project $PROJECT)"
echo "App:     $APP_URL ($MODE)"

OUT="runs/$(date +%Y%m%d-%H%M%S)"
.venv/bin/keycase-discover "$APP_URL" \
  --project "$PROJECT" --server "$KEYCASE_URL" \
  --out "$OUT" "${MODE_ARGS[@]}" "$@"

echo
echo "Generated keywords: $OUT"
