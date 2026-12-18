#!/usr/bin/env -S -- bash -Eeuo pipefail -O inherit_errexit -O dotglob -O nullglob -O extglob -O failglob -O globstar

set -Eeuo pipefail
shopt -s inherit_errexit

BASENAME="${1##*/}"
shift -- 1

for PAT in "$@"; do
  # shellcheck disable=SC2254
  case "$BASENAME" in
  $PAT)
    exit 0
    ;;
  *)
    ;;
  esac
done

exit 1
