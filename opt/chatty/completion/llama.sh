#!/usr/bin/env -S -- bash -Eeuo pipefail -O inherit_errexit -O dotglob -O nullglob -O extglob -O failglob -O globstar

set -Eeuo pipefail
shopt -s inherit_errexit

: "${MCP_DOMAIN?}"
: "${LLAMA_API_KEY?}"

CURL=(
  curl.sh
  'llama'
  --no-buffer
  --json @-
  --header "X-Api-Key: $LLAMA_API_KEY"
  --url "https://litellm.$MCP_DOMAIN/v1/responses"
)

PARSE=(
  jq
  --exit-status
  --join-output
  --unbuffered
  'select(.type == "response.output_text.delta") | .delta // empty'
)

"${CURL[@]}" | llm-pager.sh "$@" "${PARSE[@]}"
