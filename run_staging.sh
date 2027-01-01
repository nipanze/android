#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT_DIR"

if [[ ! -f .env.local ]]; then
  echo "ERROR: Add Supabase Cloud settings to .env.local first." >&2
  exit 1
fi

set -a
source .env.local
set +a

if [[ -z "${SUPABASE_URL:-}" || -z "${SUPABASE_ANON_KEY:-}" ]]; then
  echo "ERROR: Set SUPABASE_URL and SUPABASE_ANON_KEY in .env.local." >&2
  exit 1
fi

EXPECTED_URL="https://lqfpeookpjtbiuhlhjut.supabase.co"
if [[ "$SUPABASE_URL" != "$EXPECTED_URL" ]]; then
  echo "ERROR: Refusing to launch with a non-Nipanze Supabase URL." >&2
  exit 1
fi

flutter run -d chrome \
  --web-port=7357 \
  --no-web-resources-cdn \
  --web-browser-flag="--disable-cache" \
  --dart-define=APP_ENV=production \
  --dart-define=SUPABASE_URL="$SUPABASE_URL" \
  --dart-define=SUPABASE_ANON_KEY="$SUPABASE_ANON_KEY"
