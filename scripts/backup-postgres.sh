#!/usr/bin/env bash
set -euo pipefail
umask 077
if [ "$#" -ne 2 ]; then
  printf 'Uso: %s {dev|staging|prod} <directorio de destino>\n' "$0" >&2
  exit 2
fi
case "$1" in dev|staging|prod) ;; *) printf 'Entorno no válido.\n' >&2; exit 2 ;; esac
compose="$(dirname -- "${BASH_SOURCE[0]}")/compose.sh"
mkdir -p -- "$2"
archive=$(mktemp -- "$2/pulsolocal-$1-$(date -u +%Y%m%dT%H%M%SZ)-XXXXXX.dump.part")
trap 'rm -f -- "$archive"' EXIT
"$compose" "$1" exec -T --user postgres postgres pg_dump -U postgres --lock-wait-timeout=10s -Fc pulsolocal > "$archive"
# Comprueba que el catálogo del dump es legible antes de publicar la copia.
"$compose" "$1" exec -T --user postgres postgres pg_restore --list < "$archive" > /dev/null
final=${archive%.part}
mv -- "$archive" "$final"
trap - EXIT
printf '%s\n' "$final"
