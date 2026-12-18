#!/usr/bin/env -S -- bash -Eeuo pipefail -O inherit_errexit -O dotglob -O nullglob -O extglob -O failglob -O globstar

set -Eeuo pipefail
shopt -s inherit_errexit

BASE="$(realpath -- "$0")"
BASE="${BASE%/*}"
ROOT="$BASE/../.."

set -a
# shellcheck disable=SC1091
source -- "$ROOT/.env"
set +a

PI="$ROOT/node_modules/.bin/pi"
EXEC=(
  "$ROOT/opt/libexec/harness.sh"
  "$PI" "$@"
)

export -- PI_CODING_AGENT_DIR="$ROOT/var/pi"
"${EXEC[@]}"
