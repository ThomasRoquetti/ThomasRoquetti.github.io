#!/usr/bin/env bash
# Lints the page with html-validate and checks referenced local files exist.
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"

echo "→ Validating HTML"
npx --yes html-validate@9 "$PROJECT_DIR/index.html"

echo "→ Checking local assets"
grep -oE 'href="[^":#]+\.(css|svg)"' "$PROJECT_DIR/index.html" | cut -d'"' -f2 | while read -r asset; do
  test -f "$PROJECT_DIR/$asset" || { echo "Missing asset: $asset"; exit 1; }
  echo "  ok: $asset"
done

echo "✓ All checks passed"
