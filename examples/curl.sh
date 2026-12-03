#!/bin/sh
# One request to GLM-5.3 Abliterated. Set OATHBREAKER_API_KEY first (see the README).
# Running it uses a little prepaid credit.
set -eu
: "${OATHBREAKER_API_KEY:?Set OATHBREAKER_API_KEY first (see the README)}"

curl --fail-with-body --silent --show-error --max-time 650 \
  https://oathbreaker.ai/v1/chat/completions \
  -H "Authorization: Bearer $OATHBREAKER_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "oathbreaker-glm-5.3",
    "messages": [{"role": "user", "content": "Suggest three tests for a CSV import tool."}],
    "max_tokens": 2048,
    "reasoning_effort": "low",
    "stream": false
  }'
echo
