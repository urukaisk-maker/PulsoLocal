# Arquitectura y evolución

```mermaid
flowchart LR
    V[Navegador] --> C[Caddy: portada estática y HTTPS]
    E[Equipo editorial] --> C
    C -->|app_net| D[Directus]
    D -->|data_net| P[(PostgreSQL + PostGIS)]
```

Caddy sirve el frontend desde `/srv`; la portada puede arrancar aunque la API no esté disponible. Para el portal, sólo la consulta de noticias llega a Directus: Caddy fija colección, campos y límite, sin reenviar cookies, autorización ni el query del navegador. Directus mantiene los borradores en una colección privada y aplica su política pública aun cuando se accede desde el dominio editorial, que sirve su panel y su API autenticada. Los navegadores no necesitan CORS para la portada.

| Red | Servicios | Exposición |
| --- | --- | --- |
| `public_net` | Caddy | HTTP/HTTPS en servidor; dos puertos sólo en loopback en dev |
| `app_net` | Caddy, Directus | Interna. Caddy reenvía explícitamente las rutas de portal y CMS |
| `data_net` | Directus, PostgreSQL | Interna. PostgreSQL no publica puertos |
| `monitor_net` | Futura | Observabilidad, sin publicar colectores |

Persisten `pg_data`, `uploads`, `caddy_data` (certificados y claves) y `caddy_config`. Los proyectos Compose `pulsolocal-dev`, `pulsolocal-staging` y `pulsolocal-prod` tienen volúmenes separados. Las redes internas no ofrecen salida normal a Internet para Directus; los clientes de correo, autenticación externa o almacenamiento remoto requerirán diseñar ese acceso explícitamente.

## Modelo y orden propuesto

1. **MVP:** noticias y avisos en dos colecciones separadas: borradores y publicadas, con roles editoriales propios de Directus. Un VPS de partida `amd64` con 2 vCPU y 4 GiB es una hipótesis que hay que validar con carga real.
2. **Participación:** `zonas`, `categorias`, `eventos`, `comercios`, `ofertas`, `resenas`, `incidencias`, `encuestas`, `votos`, `suscripciones`; reutilizar usuarios, políticas, archivos y actividad de Directus. Añadir `zona_id` y permisos por ámbito. Usar polígonos para zonas y puntos para incidencias, comercios y eventos. No publicar coordenadas sensibles sin revisión. Añadir moderación, CAPTCHA y límites antes de abrir formularios.
3. **Crecimiento:** medir antes de incorporar PgBouncer, Redis, un gestor de colas, búsqueda con Meilisearch o almacenamiento S3 para escalar a más de una instancia. Usar un servicio de BD gestionado y/o CDN cuando corresponda. Una zona pública no equivale a aislamiento contractual; si es necesario, separar instancias por municipio.
4. **Operación avanzada:** flujos n8n, Metabase y analítica con evaluación de privacidad; métricas Prometheus/Grafana, logs Loki con un recolector mantenido y alertas a partir de datos reales. Kuma para disponibilidad. Alta disponibilidad con orquestación sólo cuando existan objetivos medidos y operaciones capaces de sostenerla.

Los cambios de versión mayor de PostgreSQL o PostGIS requieren una migración planificada, no sólo actualizar una etiqueta de Compose.
