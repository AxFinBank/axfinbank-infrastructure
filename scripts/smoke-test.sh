#!/usr/bin/env bash
# End-to-end smoke test, bypassing the gateway (no JWT required).
# Opens two accounts, activates them, and posts a transfer.
set -euo pipefail

ACCOUNTS=${ACCOUNTS:-http://127.0.0.1:8082}
TXNS=${TXNS:-http://127.0.0.1:8083}
CUSTOMER=${CUSTOMER:-11111111-1111-1111-1111-111111111111}

new_account() {
  curl -sf -X POST "$ACCOUNTS/accounts" -H 'Content-Type: application/json' -d "{
    \"type\":\"CHECKING\",\"currency\":\"EUR\",\"customerId\":\"$CUSTOMER\",
    \"overdraftLimit\":1000,\"dailyDebitLimit\":1000,\"singleTxnLimit\":500
  }" | jq -r .id
}

activate() {
  curl -sf -X PATCH "$ACCOUNTS/accounts/$1/status" -H 'Content-Type: application/json' \
    -d '{"status":"ACTIVE","reason":"smoke test"}' >/dev/null
}

A=$(new_account); activate "$A"
B=$(new_account); activate "$B"
echo "source=$A  dest=$B"

KEY="smoke-$(date +%s)"
RESP_FILE=$(mktemp)
trap 'rm -f "$RESP_FILE"' EXIT

HTTP_CODE=$(curl -sS -o "$RESP_FILE" -w "%{http_code}" -X POST "$TXNS/transactions" \
  -H 'Content-Type: application/json' \
  -H "Idempotency-Key: $KEY" \
  -d "{\"fromAccountId\":\"$A\",\"toAccountId\":\"$B\",\"amount\":100,\"currency\":\"EUR\"}")

if [[ "$HTTP_CODE" -lt 200 || "$HTTP_CODE" -ge 300 ]]; then
  echo "Transfer request failed (HTTP $HTTP_CODE)."
  if ! jq . "$RESP_FILE" 2>/dev/null; then
    cat "$RESP_FILE"
  fi
  exit 1
fi

jq . "$RESP_FILE"
