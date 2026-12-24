#!/usr/bin/env -S -- bash -Eeuo pipefail -O inherit_errexit -O dotglob -O nullglob -O extglob -O failglob -O globstar

set -Eeuo pipefail
shopt -s inherit_errexit

BASE="$(realpath -- "$0")"
BASE="${BASE%/*}"
ROOT="$BASE/../.."

case "$OSTYPE" in
darwin*)
  export -- SSL_CERT_FILE=/etc/ssl/cert.pem
  ;;
*)
  ;;
esac

DENV=("$ROOT/var/nix/bin/denv" "$ROOT/.env")
MCP="$("${DENV[@]}" "$ROOT/var/nix/bin/envsubst" < "$ROOT/opt/claude-code/local-plugins/omnibus/.mcp.json")"
LS="$(jq -e 'del(."$schema")' "$BASE/codex.json" | "$BASE/libexec/codex.jq" --raw-output --argjson mcp "$MCP")"
readarray -t LINES --- <<< "$LS"

ARGV=(--no-daemon)
case "${1:-}" in
"" | exec | review | resume | fork | app-server | mcp-server | exec-server)
  ARGV+=(--strict-config)
  ;;
*)
  ;;
esac
for LINE in "${LINES[@]}"; do
  ARGV+=(--config "$LINE")
done

EXEC=(
  "${DENV[@]}"
  "$ROOT/opt/libexec/harness.sh"
  ~/.local/nix/bin/codex "${ARGV[@]}"
  "$@"
)

export -- CODEX_HOME="$ROOT/var/codex"
"${EXEC[@]}"
