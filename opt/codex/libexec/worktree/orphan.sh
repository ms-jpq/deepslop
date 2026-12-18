#!/usr/bin/env -S -- bash -Eeuo pipefail -O inherit_errexit -O dotglob -O nullglob -O extglob -O failglob -O globstar

set -Eeuo pipefail
shopt -s inherit_errexit

DIR="$1"
BRANCH="$2"

if [[ -e "$DIR/.git" ]]; then
  exit
fi

COMMON="$(git rev-parse --path-format=absolute --git-common-dir)"
ROOT="${COMMON%/.git}"

ORPHAN=(git -C "$ROOT" worktree add --quiet --orphan -b "$BRANCH" -- "$DIR")

if [[ -d $DIR ]] && find "$DIR" -mindepth 1 -print -quit | grep -e . > /dev/null; then
  STASH="$(mktemp --dry-run --tmpdir="$ROOT")"
  mv -- "$DIR" "$STASH"
  "${ORPHAN[@]}"
  mv -- "$STASH"/* "$DIR/"
  rm -fr -- "$STASH"
else
  "${ORPHAN[@]}"
fi
