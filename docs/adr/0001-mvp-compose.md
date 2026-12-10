# ADR 0001: empezar con Compose, Caddy y Directus

**Estado:** aceptada para el MVP.

**Contexto:** se busca una primera versión editable sin construir un CMS propio y con un camino hacia geolocalización. El repositorio inicia sin infraestructura.

**Decisión:** PostgreSQL + PostGIS para persistencia, Directus para administración y permisos, y Caddy para TLS, portal estático y la ruta de lectura pública. La primera colección se configura en Directus; su contrato se prueba en CI. No introducir cachés, almacenamiento distribuido ni un orquestador antes de justificar su coste operativo.

**Consecuencias:** despliegue de un único nodo y archivos locales, sin alta disponibilidad. No hay pila de monitorización ni conectores de publicación externa aún. La aplicación debe seguir validando permisos por colección y registro: el proxy no sustituye esa política.
