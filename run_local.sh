#!/bin/bash
set -a
source .env.local
set +a

if [[ -z "${LOCAL_SUPABASE_URL:-}" || -z "${LOCAL_ANON_KEY:-}" ]]; then
  echo "Local Supabase is not configured. Start the local Supabase stack, then set LOCAL_SUPABASE_URL and LOCAL_ANON_KEY in .env.local." >&2
  exit 1
fi

case "$LOCAL_SUPABASE_URL" in
  http://localhost:*|http://127.0.0.1:*|http://[::1]:*) ;;
  *)
    echo "run_local.sh only accepts a loopback LOCAL_SUPABASE_URL; refusing to run the demo against a hosted backend." >&2
    exit 1
    ;;
esac

flutter run -d chrome \
  --web-port=7357 \
  --no-web-resources-cdn \
  --web-browser-flag="--disable-cache" \
  --dart-define=APP_ENV=development \
  --dart-define=SUPABASE_URL=$LOCAL_SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$LOCAL_ANON_KEY
