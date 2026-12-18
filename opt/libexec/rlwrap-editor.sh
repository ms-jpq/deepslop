#!/usr/bin/env -S -- bash -Eeuo pipefail -O inherit_errexit -O dotglob -O nullglob -O extglob -O failglob -O globstar

set -Eeuo pipefail
shopt -s inherit_errexit

: "${EDITOR?}"

FILE="$*"

"$EDITOR" "$FILE"
exec -- awk -- '{printf("%s%s", $0, "\\ ")}' "$FILE"
