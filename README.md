# Pulso Local

Plataforma hiperlocal para barrios, ciudades y comarcas. Esta primera versión reúne **noticias y avisos moderados**, una portada pública y un panel editorial de Directus. Se usan imágenes publicadas por sus respectivos proyectos; no hay que compilar ni mantener un backend propio.

## Arrancar en cinco pasos

1. Instala Docker Engine o Docker Desktop con **Docker Compose v2**. La imagen PostGIS seleccionada es `amd64`; en ARM, usa un host `amd64` o un entorno con emulación `amd64` ya configurada.
2. Copia `.env.example` a `.env` con permisos restringidos: `install -m 600 .env.example .env`. Rellena el correo de administración y genera un valor distinto para cada contraseña y secreto con `openssl rand -hex 32`.
3. Ejecuta `./scripts/compose.sh dev up -d --wait`. Consulta `./scripts/compose.sh dev ps` para ver el estado.
4. Entra en el [panel editorial](http://localhost:8081/admin). Crea las colecciones editoriales, limita los permisos públicos y publica una primera entrada siguiendo la [guía de Directus](config/directus/README.md). **El esquema no se importa automáticamente**.
5. Abre la [portada](http://localhost:8080). Usa [Ver demostración](http://localhost:8080/?demo=1) para probar los filtros con publicaciones ficticias, incluso antes de configurar la colección.

Para importar la muestra ficticia en Directus, consulta [Arranque local](docs/despliegue.md#arranque-local). Desarrollo publica los puertos del proxy sólo en el equipo local. Para parar sin perder datos: `./scripts/compose.sh dev down`. No añadas `-v` si quieres conservarlos.

## Demostración en GitHub Pages

La [demo de GitHub Pages](https://urukaisk-maker.github.io/PulsoLocal/) es estática, usa datos ficticios y no llama al backend local. Consulta el [proceso de publicación](docs/despliegue.md#github-pages).

## Qué incluye y qué falta

| Incluido | Próximas fases |
| --- | --- |
| Portada estática con API de lectura del mismo origen | Agenda, directorio, ofertas y reseñas |
| Directus para edición y publicación; PostgreSQL + PostGIS privado | Incidencias con revisión y geolocalización; mapa en vivo |
| Compose para desarrollo, staging y producción; Caddy con HTTPS en servidor | Encuestas, suscripciones, boletín y notificaciones |
| Validación y prueba de integración en GitHub Actions, escaneo de imágenes y releases por etiqueta | Automatización n8n, monitorización, analítica y despliegue automático |
| Volcado de PostgreSQL y verificación de restauración en una base de pruebas | Copia externa programada, archivos y recuperación a un punto en el tiempo |

Lee la [arquitectura y el plan de fases](docs/arquitectura.md), la [guía de despliegue](docs/despliegue.md), las [copias y recuperación](docs/backups-y-recuperacion.md), la [seguridad y privacidad](docs/seguridad.md) y el [runbook](docs/runbook-incidencias.md).

La licencia MIT de este repositorio no sustituye las licencias de las imágenes y servicios de terceros.
