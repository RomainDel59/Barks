#!/usr/bin/env bash
# Copies the addon into the game's AddOns folder set in .env
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ ! -f "$ROOT/.env" ]]; then
  echo "Missing .env file: copy .env.example to .env and set WOW_ADDONS_DIR." >&2
  exit 1
fi
# shellcheck source=/dev/null
source "$ROOT/.env"

if [[ -z "${WOW_ADDONS_DIR:-}" || ! -d "$WOW_ADDONS_DIR" ]]; then
  echo "WOW_ADDONS_DIR is not set or does not exist." >&2
  exit 1
fi

TARGET="$WOW_ADDONS_DIR/Barks"
rm -rf "$TARGET"
mkdir -p "$TARGET"
cp -r "$ROOT"/Barks.toc "$ROOT"/*.lua "$ROOT"/Lines "$ROOT"/Locales "$ROOT"/LICENSE "$TARGET"/

echo "Barks deployed."
