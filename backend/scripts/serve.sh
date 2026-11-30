#!/usr/bin/env sh
set -eu

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PB_EXE="${PB_EXE:-$ROOT/pocketbase}"

if [ ! -x "$PB_EXE" ]; then
  echo "PocketBase executable not found: $PB_EXE" >&2
  echo "Download PocketBase 0.41.1 and place it in backend/pocketbase" >&2
  exit 1
fi

exec "$PB_EXE" serve \
  --http=127.0.0.1:8090 \
  --dir="$ROOT/pb_data" \
  --hooksDir="$ROOT/pb_hooks" \
  --migrationsDir="$ROOT/pb_migrations"
