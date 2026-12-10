#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 3 ] || ! [[ "$3" =~ ^pulsolocal_restore(_[a-z0-9]+)?$ ]]; then
  printf 'Uso: %s {dev|staging} <archivo.dump> <pulsolocal_restore[_sufijo]>\n' "$0" >&2
  exit 2
fi
case "$1" in dev|staging) ;; *) printf 'Usa una instancia de pruebas, no producción.\n' >&2; exit 2 ;; esac
[ -s "$2" ] || { printf 'No hay una copia legible en %s.\n' "$2" >&2; exit 1; }
compose="$(dirname -- "${BASH_SOURCE[0]}")/compose.sh"
db=("$compose" "$1" exec -T --user postgres postgres)
# createdb falla si el nombre ya existe; nunca se modifica una base existente.
"${db[@]}" createdb -U postgres -T template0 "$3"
"${db[@]}" pg_restore -U postgres -d "$3" --exit-on-error --single-transaction < "$2"
"${db[@]}" psql -U postgres -d "$3" -v ON_ERROR_STOP=1 -c 'SELECT PostGIS_Version();'
