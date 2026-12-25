#!/bin/sh
# DEMO Merchant database, first start: the read-only role BlocRA connects
# with, the store schema, the 24 Dec 2026 testnet run's orders, and grants.
set -eu
psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" -v rpw="$BLOCRA_READER_PASSWORD" <<'SQL'
CREATE ROLE blocra_reader LOGIN PASSWORD :'rpw' NOSUPERUSER NOCREATEDB NOCREATEROLE;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
SQL
for f in schema.sql orders.sql grant-reader.sql; do
  psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" -f "/demo-merchant/$f"
done
