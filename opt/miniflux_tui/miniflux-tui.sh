#!/usr/bin/env -S -- bash -Eeuo pipefail -O inherit_errexit -O dotglob -O nullglob -O extglob -O failglob -O globstar

set -Eeuo pipefail
shopt -s inherit_errexit

BASE="$(realpath -- "$0")"
export -- PYTHONPATH="${BASE%/*}/..${PYTHONPATH:+:$PYTHONPATH}"

exec -- python3 -P -m miniflux_tui "$@"
