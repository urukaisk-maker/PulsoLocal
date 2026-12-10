"""Comprueba los recursos locales del artefacto como si se sirviera bajo /PulsoLocal/."""
from html.parser import HTMLParser
from pathlib import Path
import re
import sys
from urllib.parse import unquote, urljoin, urlsplit

BASE = 'https://urukaisk-maker.github.io/PulsoLocal/'
ORIGIN = urlsplit(BASE)
FORBIDDEN = re.compile(r'\blocalhost\b|127\.0\.0\.1|\[::1\]|\.env(?:\b|_)|/api/noticias|directus:8055', re.I)


class Page(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links = []
        self.ids = set()

    def handle_starttag(self, tag, attrs):
        for key, value in attrs:
            if key == 'id' and value:
                self.ids.add(value)
            if key in {'href', 'src', 'action'} and value:
                self.links.append(value)


def site_url(path):
    if path.name == 'index.html':
        return BASE if path.parent == Path('.') else BASE + path.parent.as_posix() + '/'
    return BASE + path.as_posix()


def main(root):
    errors = []
    pages = {}
    for path in sorted(root.rglob('*')):
        if path.name.startswith('.env'):
            errors.append(f'Archivo de entorno no permitido: {path.name}')
        if not path.is_file() or path.suffix not in {'.html', '.json'} and path != root / 'noticias.js':
            continue
        text = path.read_text(encoding='utf-8')
        if match := FORBIDDEN.search(text):
            errors.append(f'Referencia local no permitida en {path.relative_to(root)}: {match.group()}')
        if path.suffix == '.html':
            page = Page()
            page.feed(text)
            pages[path.relative_to(root)] = page
    portada = (root / 'index.html').read_text(encoding='utf-8')
    if 'data-mode="pages"' not in portada or 'id="modo-demo" class="aviso">Demo con datos de ejemplo' not in portada:
        errors.append('No está activo el modo demo con aviso visible')
    if not (root / 'demo.json').is_file():
        errors.append('Falta el JSON estático de la demo')
    if 'class="mermaid"' not in (root / 'docs/arquitectura/index.html').read_text(encoding='utf-8'):
        errors.append('MkDocs no ha preparado el diagrama de arquitectura para Mermaid')
    for path, page in pages.items():
        for link in page.links:
            url = urlsplit(urljoin(site_url(path), link))
            if (url.scheme, url.netloc) != (ORIGIN.scheme, ORIGIN.netloc):
                continue
            if not url.path.startswith(ORIGIN.path):
                errors.append(f'{path}: {link} sale de {ORIGIN.path}')
                continue
            relative = Path(unquote(url.path.removeprefix(ORIGIN.path)))
            if relative.is_absolute() or '..' in relative.parts:
                errors.append(f'{path}: ruta no válida: {link}')
                continue
            if (root / relative).is_dir():
                relative /= 'index.html'
            if not (root / relative).is_file():
                errors.append(f'{path}: recurso no encontrado: {link}')
            elif url.fragment and relative in pages and unquote(url.fragment) not in pages[relative].ids:
                errors.append(f'{path}: ancla no encontrada: {link}')
    if errors:
        raise SystemExit('\n'.join(errors))
    print(f'{len(pages)} páginas HTML verificadas bajo {ORIGIN.path}')


if __name__ == '__main__':
    main(Path(sys.argv[1]))
