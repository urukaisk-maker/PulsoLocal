# Datos ficticios

[`demo.json`](demo.json) es el único origen de los registros de ejemplo. Caddy sirve el archivo para la demo local. Pages genera su propia copia estática con `scripts/seed-noticias.py --demo`. No se inserta nada en Directus de forma automática.

Para introducir los ejemplos en un Directus de desarrollo, genera un array importable con `python3 scripts/seed-noticias.py > noticias-ejemplo.json` e impórtalo en `noticias_publicadas`. No uses este archivo en staging ni producción.
