"""Crea la portada estática y publica sólo la documentación marcada como pública."""
from pathlib import Path
import re
import sys

stage = Path(sys.argv[1])
html = Path('frontend/index.html').read_text(encoding='utf-8')
for old, new in (
    ('data-feed="/api/noticias"', 'data-mode="pages"'),
    ('id="modo-demo" class="aviso" hidden', 'id="modo-demo" class="aviso"'),
    ('id="enlace-modo" href="?demo=1">Ver demostración', 'href="./docs/">Documentación'),
    ('<p id="estado"', '<p>Los formularios de incidencias y reseñas no están disponibles en la demo.</p>\n      <p id="estado"'),
):
    if html.count(old) != 1:
        raise SystemExit(f'La plantilla de la demo no coincide: {old}')
    html = html.replace(old, new, 1)
(stage / 'site/index.html').write_text(html, encoding='utf-8')
for path in sorted(Path('docs').rglob('*.md')):
    target = stage / path
    target.parent.mkdir(parents=True, exist_ok=True)
    text = path.read_text(encoding='utf-8')
    text = re.sub(r'<!-- solo-repo:start -->.*?<!-- solo-repo:end -->', '', text, flags=re.S)
    if '<!-- solo-repo:' in text:
        raise SystemExit(f'Marcadores de publicación desparejados: {path}')
    target.write_text(text, encoding='utf-8')
