#!/usr/bin/env -S -- bash -Eeuo pipefail -O inherit_errexit -O dotglob -O nullglob -O extglob -O failglob -O globstar

set -Eeuo pipefail
shopt -s inherit_errexit

JSON="${0%/*}/../../claude-code/local-plugins/omnibus/.mcp.json"
SERVERS="$(jq --exit-status --raw-input --null-input --compact-output '[inputs]')"

read -r -d '' -- JQ <<- 'JQ' || true
[to_entries[] | .value.type = "url" | select(.key | IN($servers[]))] | from_entries
JQ

jq --argjson servers "$SERVERS" "$JQ" < "$JSON" | envsubst
