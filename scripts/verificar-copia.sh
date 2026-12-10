#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 3 ] || ! [[ "$3" =~ ^pulsolocal_restore(_[a-z0-9]{1,44})?$ ]]; then
  printf 'Uso: %s {dev|staging} <archivo.dump> <pulsolocal_restore[_sufijo]>\n' "$0" >&2
  exit 2
fi
case "$1" in dev|staging) ;; *) printf 'Usa una instancia de pruebas, no producción.\n' >&2; exit 2 ;; esac
[[ -f "$2" && -r "$2" && -s "$2" ]] || { printf 'No hay una copia legible en %s.\n' "$2" >&2; exit 1; }
compose="$(dirname -- "${BASH_SOURCE[0]}")/compose.sh"
db=("$compose" "$1" exec -T --user postgres postgres)
# Rechaza archivos inválidos antes de crear la base. Esto no sustituye el restore.
"${db[@]}" pg_restore --list < "$2" > /dev/null
# CREATE DATABASE falla si el nombre ya existe. No permitas conexiones hasta
# haber retirado el permiso que PostgreSQL concede a PUBLIC por defecto.
"${db[@]}" psql -U postgres -d postgres -v ON_ERROR_STOP=1 -v "restore_db=$3" <<'SQL'
CREATE DATABASE :"restore_db" TEMPLATE template0 ALLOW_CONNECTIONS false;
REVOKE CONNECT ON DATABASE :"restore_db" FROM PUBLIC;
ALTER DATABASE :"restore_db" ALLOW_CONNECTIONS true;
SQL
"${db[@]}" pg_restore -U postgres -d "$3" --exit-on-error --single-transaction < "$2"
"${db[@]}" psql -U postgres -d "$3" -v ON_ERROR_STOP=1 -c 'SELECT PostGIS_Version();'
