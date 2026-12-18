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

case "$OSTYPE" in
darwin*)
  CC='/opt/homebrew/bin/claude'
  ;;
linux*)
  CC='/usr/bin/claude-code'
  ;;
*)
  exit 2
  ;;
esac

shopt -u failglob
PLUGINS=(
  "$BASE/local-plugins"/*/
  "$ROOT/var/claude-plugins"/*/
)
shopt -s failglob

ARGV=("$@")
for PLUGIN in "${PLUGINS[@]}"; do
  ARGV+=(--plugin-dir "$PLUGIN")
done

EXEC=(
  "$ROOT/opt/libexec/harness.sh"
  "$CC" "${ARGV[@]}"
)

export -- CLAUDE_CONFIG_DIR="$ROOT/var/claude"
if [[ -t 0 ]]; then
  clear -x
fi

"${EXEC[@]}"
