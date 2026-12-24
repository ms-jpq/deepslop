#!/usr/bin/env -S -- bash -Eeuo pipefail -O inherit_errexit -O dotglob -O nullglob -O extglob -O failglob -O globstar

set -Eeuo pipefail
shopt -s inherit_errexit

BASE="$(realpath -- "$0")"
DIR="${BASE%/*}"
PATH="$DIR:$PATH"
DIRS=(
  "$DIR"
  "$DIR/../chatty"
  "$DIR/../llama"
  "$DIR/../anthropic"
  "$DIR/../openai"
)

PROGRAM="${1:-""}"
case "$PROGRAM" in
'')
  exec -- find "${DIRS[@]}" -name 'llm-*.sh' -exec basename -- '{}' ';'
  ;;
*)
  shift -- 1
  ROOT="$DIR/../.."

  for DIR in "${DIRS[@]}"; do
    SH="$DIR/llm-$PROGRAM.sh"
    if [[ -x $SH ]]; then
      PATH="$DIR:$PATH"
      exec -- "$ROOT/var/nix/bin/denv" "$ROOT/.env" "$SH" "$@"
    fi
  done
  set -x
  exit 127
  ;;
esac
