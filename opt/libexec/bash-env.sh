#!/usr/bin/env -S -- bash -Eeuo pipefail -O inherit_errexit -O dotglob -O nullglob -O extglob -O failglob -O globstar

set -Eeu -o pipefail
shopt -s inherit_errexit dotglob nullglob extglob failglob globstar

unset -- BASH_ENV
PATH="$HOME/.local/nix/bin:$PATH"
