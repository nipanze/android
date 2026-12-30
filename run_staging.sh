#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT_DIR"

if [[ ! -f .env.local ]]; then
  echo "ERROR: Add staging Supabase settings to .env.local first." >&2
  exit 1
fi

set -a
source .env.local
set +a

if [[ -z "${STAGING_SUPABASE_URL:-}" || -z "${STAGING_SUPABASE_ANON_KEY:-}" ]]; then
  echo "ERROR: Set STAGING_SUPABASE_URL and STAGING_SUPABASE_ANON_KEY in .env.local." >&2
  exit 1
fi

EXPECTED_URL="https://gxzzeceszdvinzicfsuh.supabase.co"
if [[ "$STAGING_SUPABASE_URL" != "$EXPECTED_URL" ]]; then
  echo "ERROR: Refusing to launch staging with a non-staging Supabase URL." >&2
  exit 1
fi

flutter run -d chrome \
  --web-port=7357 \
  --no-web-resources-cdn \
  --web-browser-flag="--disable-cache" \
  --dart-define=APP_ENV=staging \
  --dart-define=SUPABASE_URL="$STAGING_SUPABASE_URL" \
  --dart-define=SUPABASE_ANON_KEY="$STAGING_SUPABASE_ANON_KEY"
