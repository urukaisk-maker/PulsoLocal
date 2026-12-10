#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
usage() {
  printf 'Uso: %s {dev|staging|prod} <comando de Docker Compose>\n' "$0" >&2
  exit 2
}
[ "$#" -ge 2 ] || usage
env=$1
shift
case "$env" in
  dev) files=(-f docker/compose.dev.yml); fallback=.env ;;
  staging) files=(-f docker/compose.prod.yml -f docker/compose.staging.yml); fallback=.env.staging ;;
  prod) files=(-f docker/compose.prod.yml); fallback=.env.prod ;;
  *) usage ;;
esac
env_file=${PULSO_ENV_FILE:-$fallback}
if [ ! -r "$env_file" ]; then
  printf 'No se puede leer %s. Copia .env.example y completa sus variables.\n' "$env_file" >&2
  exit 1
fi
exec docker compose --env-file "$env_file" -p "pulsolocal-$env" \
  -f docker/compose.base.yml "${files[@]}" "$@"
