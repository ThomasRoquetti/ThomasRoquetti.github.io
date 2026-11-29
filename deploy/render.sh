#!/usr/bin/env bash
# Renders CNAME, .nojekyll and the is-a.dev registration JSON from deploy/config.sh.
# Re-run after editing the config; it always overwrites the generated files.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CONFIG="$ROOT/deploy/config.sh"

[[ -f "$CONFIG" ]] || { echo "Missing $CONFIG"; exit 1; }

# shellcheck disable=SC1090
source "$CONFIG"

for var in ORIGIN GITHUB_USER HOST; do
  [[ -n "${!var:-}" ]] || { echo "Empty $var in deploy/config.sh"; exit 1; }
done

# GitHub Pages only accepts a bare host; strip scheme, path and trailing slash.
ORIGIN_CLEAN="${ORIGIN#*://}"
ORIGIN_CLEAN="${ORIGIN_CLEAN%%/*}"
LABEL="${DOMAIN%%.*}"

echo "→ Domain: ${DOMAIN:-none (github.io address)}"
echo "→ Origin: $ORIGIN_CLEAN ($HOST)"

# No DOMAIN means no custom domain, so CNAME must not exist.
if [[ -n "${DOMAIN:-}" ]]; then
  printf '%s\n' "$DOMAIN" > "$ROOT/CNAME"
  echo "  wrote CNAME"
else
  rm -f "$ROOT/CNAME"
  echo "  removed CNAME (no custom domain)"
fi

# .nojekyll keeps files that start with an underscore (for example _next) published.
touch "$ROOT/.nojekyll"
echo "  wrote .nojekyll"

JSON_FILE="$ROOT/deploy/registration.json"
OWNER_USER="$GITHUB_USER" OWNER_EMAIL="${EMAIL:-}" CNAME_TARGET="$ORIGIN_CLEAN" \
python3 - "$JSON_FILE" <<'PY'
import json, os, sys

owner = {"username": os.environ["OWNER_USER"]}
if os.environ["OWNER_EMAIL"]:
    owner["email"] = os.environ["OWNER_EMAIL"]

data = {"owner": owner, "records": {"CNAME": os.environ["CNAME_TARGET"]}}
with open(sys.argv[1], "w", encoding="utf-8") as handle:
    json.dump(data, handle, indent=2)
    handle.write("\n")
PY
echo "  wrote deploy/registration.json"

if [[ -z "${DOMAIN:-}" ]]; then
  echo "
Served at https://$ORIGIN_CLEAN/${SITE_REPO:-}/"
  exit 0
fi

cat <<MSG

Next steps:
  1. Fork is-a-dev/register and copy deploy/registration.json to domains/$LABEL.json
  2. Open the pull request from your own GitHub account
  3. After the merge, set the custom domain in $HOST to $DOMAIN
MSG
