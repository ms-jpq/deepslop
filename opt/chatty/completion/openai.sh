#!/usr/bin/env -S -- bash -Eeuo pipefail -O inherit_errexit -O dotglob -O nullglob -O extglob -O failglob -O globstar

set -Eeuo pipefail
shopt -s inherit_errexit

: "${OPENAI_API_KEY?}"

CURL=(
  curl.sh
  'openai'
  --no-buffer
  --json @-
  --header "X-Api-Key: $OPENAI_API_KEY"
  --url "${OPENAI_BASE_URL:-"https://api.openai.com"}/v1/responses"
)

if [[ -n ${LITELLM_API_KEY:-""} ]]; then
  CURL+=(--header "Authorization: Bearer $LITELLM_API_KEY")
fi

PARSE=(
  jq
  --exit-status
  --join-output
  --unbuffered
  'if .type == "response.mcp_call_arguments.delta" then empty else .delta // empty end'
)

"${CURL[@]}" | llm-pager.sh "$@" "${PARSE[@]}"
