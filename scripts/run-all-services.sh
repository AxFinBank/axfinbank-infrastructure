#!/usr/bin/env bash
# Launches the four Spring Boot services locally in four tmux panes.
# Assumes `local/docker-compose` is already up and healthy.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SESSION=axfinbank

# Shared env — override via .env if needed.
export AXFINBANK_CBS_LEDGER_DB_URL=${AXFINBANK_CBS_LEDGER_DB_URL:-jdbc:postgresql://localhost:5432/axfinbank_cbs_ledger}
export AXFINBANK_CBS_LEDGER_DB_USER=${AXFINBANK_CBS_LEDGER_DB_USER:-axfinbank_cbs_ledger_app}
export AXFINBANK_CBS_LEDGER_DB_PASSWORD=${AXFINBANK_CBS_LEDGER_DB_PASSWORD:-changeme}

export AXFINBANK_CBS_ACCOUNTS_DB_URL=${AXFINBANK_CBS_ACCOUNTS_DB_URL:-jdbc:postgresql://localhost:5432/axfinbank_cbs_accounts}
export AXFINBANK_CBS_ACCOUNTS_DB_USER=${AXFINBANK_CBS_ACCOUNTS_DB_USER:-axfinbank_cbs_accounts_app}
export AXFINBANK_CBS_ACCOUNTS_DB_PASSWORD=${AXFINBANK_CBS_ACCOUNTS_DB_PASSWORD:-changeme}
export AXFINBANK_CBS_ACCOUNTS_LEDGER_BASE_URL=${AXFINBANK_CBS_ACCOUNTS_LEDGER_BASE_URL:-http://127.0.0.1:8081}

export AXFINBANK_CBS_TRANSACTIONS_DB_URL=${AXFINBANK_CBS_TRANSACTIONS_DB_URL:-jdbc:postgresql://localhost:5432/axfinbank_cbs_transactions}
export AXFINBANK_CBS_TRANSACTIONS_DB_USER=${AXFINBANK_CBS_TRANSACTIONS_DB_USER:-axfinbank_cbs_transactions_app}
export AXFINBANK_CBS_TRANSACTIONS_DB_PASSWORD=${AXFINBANK_CBS_TRANSACTIONS_DB_PASSWORD:-changeme}
export AXFINBANK_CBS_TRANSACTIONS_ACCOUNTS_BASE_URL=${AXFINBANK_CBS_TRANSACTIONS_ACCOUNTS_BASE_URL:-http://127.0.0.1:8082}
export AXFINBANK_CBS_TRANSACTIONS_LEDGER_BASE_URL=${AXFINBANK_CBS_TRANSACTIONS_LEDGER_BASE_URL:-http://127.0.0.1:8081}

export AXFINBANK_KAFKA_BOOTSTRAP_SERVERS=${AXFINBANK_KAFKA_BOOTSTRAP_SERVERS:-localhost:9092}
export AXFINBANK_KEYCLOAK_ISSUER_URI=${AXFINBANK_KEYCLOAK_ISSUER_URI:-http://localhost:8088/realms/axfinbank}

if ! command -v tmux >/dev/null; then
  echo "tmux not found. Install it or run each 'mvn spring-boot:run' manually (see README)."
  exit 1
fi

tmux kill-session -t "$SESSION" 2>/dev/null || true
tmux new-session -d -s "$SESSION" -n ledger      "cd $ROOT/axfinbank-cbs-ledger && mvn spring-boot:run"
tmux new-window  -t "$SESSION"    -n accounts    "cd $ROOT/axfinbank-cbs-accounts && mvn spring-boot:run"
tmux new-window  -t "$SESSION"    -n transactions "cd $ROOT/axfinbank-cbs-transactions && mvn spring-boot:run"
tmux new-window  -t "$SESSION"    -n gateway     "cd $ROOT/axfinbank-api-gateway && SERVER_PORT=8090 mvn spring-boot:run"

echo "Services launching in tmux session '$SESSION'. Attach with: tmux attach -t $SESSION"
