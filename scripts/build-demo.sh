#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
output=${1:-site}
if [[ -e "$output" || -L "$output" ]]; then
  printf 'El destino ya existe: %s. Elige un directorio nuevo.\n' "$output" >&2
  exit 2
fi
mkdir -p -- "$(dirname -- "$output")"
staging=$(mktemp -d)
trap 'rm -rf -- "$staging"' EXIT
mkdir -p "$staging/site" "$staging/docs/javascripts"
cp mkdocs.yml "$staging/"
cp -R docs-theme "$staging/"
cp frontend/{barrio.webp,estilos.css,noticias.js,pulso.svg} "$staging/site/"
python3 scripts/seed-noticias.py --demo > "$staging/site/demo.json"
python3 scripts/preparar-pages.py "$staging"
# Usa la distribución de navegador de Mermaid, sin ejecutar scripts de npm.
npm pack --ignore-scripts --silent --pack-destination "$staging" mermaid@11.17.2 > /dev/null
python3 - "$staging/mermaid-11.17.2.tgz" <<'PYTHON'
from base64 import b64encode
from hashlib import sha512
from pathlib import Path
import sys
actual = b64encode(sha512(Path(sys.argv[1]).read_bytes()).digest()).decode()
if actual != 'V6K3C8EBdEsPFZXSKMJe6ppQOENxuHARr9GvHX4hh47lAbhMRD9qf4oEK7LoaRQxULMa80/qt5gHO73aCleBBg==':
    raise SystemExit('No coincide el SHA-512 del paquete de Mermaid')
PYTHON
tar -xOzf "$staging/mermaid-11.17.2.tgz" package/dist/mermaid.min.js > "$staging/docs/javascripts/mermaid.min.js"
tar -xOzf "$staging/mermaid-11.17.2.tgz" package/LICENSE > "$staging/docs/javascripts/mermaid.LICENSE.txt"
python3 -m mkdocs build --strict --config-file "$staging/mkdocs.yml" --site-dir "$staging/site/docs"
touch "$staging/site/.nojekyll"
python3 scripts/verificar-pages.py "$staging/site"
mv -- "$staging/site" "$output"
