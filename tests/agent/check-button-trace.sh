#!/usr/bin/env bash
# Runs the button animation test in headless Chromium (playwright-core in a temp dir).
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
DEPS_DIR="${TMPDIR:-/tmp}/portfolio-test-deps"

echo "→ Installing playwright-core into $DEPS_DIR"
mkdir -p "$DEPS_DIR"
npm install --prefix "$DEPS_DIR" --no-save playwright-core@1 >/dev/null
cp "$PROJECT_DIR/tests/agent/check-button-trace.mjs" "$DEPS_DIR/"
node "$DEPS_DIR/check-button-trace.mjs" "file://$PROJECT_DIR/index.html"
