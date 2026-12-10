"""Genera JSON ficticio: un array para importar en Directus o un feed de demostración."""
import argparse
from datetime import date
import json
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--demo', action='store_true', help='generar el feed estático, con IDs')
args = parser.parse_args()
seed = Path(__file__).resolve().parents[1] / 'data/seeds/demo.json'
source = json.loads(seed.read_text(encoding='utf-8'))['data']
fields = ('titulo', 'resumen', 'tipo', 'barrio', 'fecha')
items = []
for index, item in enumerate(source, 1):
    entry = {field: item[field] for field in fields}
    if not all(isinstance(value, str) and value.strip() for value in entry.values()):
        raise SystemExit('La muestra contiene un campo de texto inválido')
    if entry['tipo'] not in {'noticia', 'aviso'} or date.fromisoformat(entry['fecha']).isoformat() != entry['fecha']:
        raise SystemExit('Tipo o fecha inválidos')
    items.append({'id': index, **entry} if args.demo else entry)
if not items:
    raise SystemExit('No hay noticias ficticias de ejemplo')
print(json.dumps({'data': items} if args.demo else items, ensure_ascii=False, indent=2))
