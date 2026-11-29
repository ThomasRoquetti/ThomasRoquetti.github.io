#!/usr/bin/env bash
# Checks that CNAME and deploy/registration.json match deploy/config.sh.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
# shellcheck disable=SC1091
source "$ROOT/deploy/config.sh"

fail() { echo "✗ $1"; exit 1; }

echo "→ Checking CNAME"
if [[ -z "${DOMAIN:-}" ]]; then
  [[ ! -f "$ROOT/CNAME" ]] || fail "CNAME exists but DOMAIN is empty; run: bash deploy/render.sh"
else
  [[ -f "$ROOT/CNAME" ]] || fail "CNAME is missing; run: bash deploy/render.sh"
  [[ "$(cat "$ROOT/CNAME")" == "$DOMAIN" ]] || fail "CNAME does not match DOMAIN ($DOMAIN)"
fi

echo "→ Checking deploy/registration.json"
JSON="$ROOT/deploy/registration.json"
[[ -f "$JSON" ]] || fail "deploy/registration.json is missing; run: bash deploy/render.sh"
OWNER=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["owner"]["username"])' "$JSON")
CNAME=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["records"]["CNAME"])' "$JSON")
[[ "$OWNER" == "$GITHUB_USER" ]] || fail "owner.username is $OWNER, expected $GITHUB_USER"
[[ "$CNAME" == "$ORIGIN" ]] || fail "records.CNAME is $CNAME, expected $ORIGIN"

echo "→ Checking .nojekyll"
[[ -f "$ROOT/.nojekyll" ]] || fail ".nojekyll is missing; run: bash deploy/render.sh"

echo "✓ Deploy config is consistent"
