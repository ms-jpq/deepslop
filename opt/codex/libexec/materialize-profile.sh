#!/usr/bin/env -S -- bash -Eeuo pipefail -O inherit_errexit -O dotglob -O nullglob -O extglob -O failglob -O globstar

set -Eeuo pipefail
shopt -s inherit_errexit

BASE="${0%/*}"
SRC="$1"
DST="$2"
DST_DIR="${DST%/*}"
ROOT="$(realpath -- "$BASE/../../..")"

export -- CODEX_HOME="$ROOT/var/codex"

mkdir -p -- "$DST_DIR"
if [[ -L $DST ]]; then
  rm -f -- "$DST"
fi
touch -- "$DST"

"$ROOT/var/nix/bin/denv" "$ROOT/.env" "$ROOT/var/nix/bin/envsubst" < "$SRC" | "$BASE/materialize-profile.awk" - "$DST" | sponge -- "$DST"
