#!/usr/bin/env -S -- bash -Eeuo pipefail -O inherit_errexit -O dotglob -O nullglob -O extglob -O failglob -O globstar

set -Eeuo pipefail
shopt -s inherit_errexit

BASE="$(realpath -- "$0")"
BASE="${BASE%/*}"
ROOT="$BASE/../.."

PI="$ROOT/node_modules/.bin/pi"
EXEC=(
  "$ROOT/var/nix/bin/denv" "$ROOT/.env"
  "$ROOT/opt/libexec/harness.sh"
  "$PI" "$@"
)

export -- PI_CODING_AGENT_DIR="$ROOT/var/pi"
"${EXEC[@]}"
