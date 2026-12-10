#!/usr/bin/env bash
# El entrypoint de PostgreSQL no propaga siempre sus opciones de shell;
# este archivo ejecutable se ejecuta como proceso separado.
set -euo pipefail
psql --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" --set ON_ERROR_STOP=1 <<'SQL'
\getenv app_password DIRECTUS_DB_PASSWORD
CREATE ROLE directus_app LOGIN PASSWORD :'app_password'
  NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
GRANT CONNECT ON DATABASE pulsolocal TO directus_app;
GRANT USAGE, CREATE ON SCHEMA public TO directus_app;
SQL
