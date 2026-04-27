#!/bin/bash
# Creates one DB per service + the application role each service owns.
# Invoked by the official postgres image on first startup.
set -euo pipefail

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" <<-EOSQL
    CREATE ROLE axfinbank_cbs_ledger_app       LOGIN PASSWORD 'changeme';
    CREATE ROLE axfinbank_cbs_accounts_app     LOGIN PASSWORD 'changeme';
    CREATE ROLE axfinbank_cbs_transactions_app LOGIN PASSWORD 'changeme';

    CREATE DATABASE axfinbank_cbs_ledger       OWNER axfinbank_cbs_ledger_app;
    CREATE DATABASE axfinbank_cbs_accounts     OWNER axfinbank_cbs_accounts_app;
    CREATE DATABASE axfinbank_cbs_transactions OWNER axfinbank_cbs_transactions_app;

    -- Convenience: superuser still works with the docker-compose creds.
    GRANT ALL PRIVILEGES ON DATABASE axfinbank_cbs_ledger       TO $POSTGRES_USER;
    GRANT ALL PRIVILEGES ON DATABASE axfinbank_cbs_accounts     TO $POSTGRES_USER;
    GRANT ALL PRIVILEGES ON DATABASE axfinbank_cbs_transactions TO $POSTGRES_USER;
EOSQL
