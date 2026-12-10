# ADR 0004: mantener el bloqueo tras comparar imágenes oficiales

**Estado:** bloqueo vigente a 10 de diciembre de 2026. No se cambian las imágenes de Compose ni se aprueban excepciones.

**Contexto:** Trivy bloquea las imágenes de PostGIS y Directus. Se compararon las referencias oficiales para `linux/amd64` con Trivy 0.77.0. [Ejecución con detalle de paquetes y versiones](https://github.com/urukaisk-maker/PulsoLocal/actions/runs/48562879022):

| Imagen | CVE críticas detectadas | Componentes |
| --- | --- | --- |
| `postgis/postgis:17-3.7` | CVE-2025-68121, CVE-2026-6653 | Biblioteca estándar Go en `gosu`; `libxml2` de Debian |
| `postgis/postgis:17-3.7-alpine` | CVE-2025-68121 | Biblioteca estándar Go en `gosu` |
| `postgis/postgis:18-3.7-alpine` | CVE-2025-68121 | Biblioteca estándar Go en `gosu` |
| `directus/directus:12.7.0` y `directus/directus:12.7.0-dhi` | CVE-2026-137199 | `cross-spawn` 7.0.6 en ambas |
| `caddy:2.11.9-alpine` | Ninguna en esta ejecución | — |

Para repetirlo, ejecuta **Escanear imágenes** manualmente con `compare_official_images=true`. En PR y ejecuciones programadas se escanean las imágenes de Compose sin las candidatas. Los errores de escaneo y los hallazgos críticos siguen haciendo fallar el trabajo en ambos modos.

**Decisión:** mantener el bloqueo y priorizar una imagen oficial corregida por cada componente. Alpine evita el hallazgo de `libxml2` en esta comparación, pero no pasa el escaneo completo. No se ha ensayado una migración a Alpine ni a PostgreSQL 18. Si se elige otra variante, restaurar un volcado en un volumen nuevo de un entorno aislado y comprobar los datos, los permisos editoriales y el acceso al portal; no reutilizar físicamente `pg_data`.

**Alternativa sólo con autorización:** evaluar una excepción temporal por CVE, digest y plataforma si hay evidencia de que el componente no es afectado en ese despliegue. El [aviso de `cross-spawn`](https://github.com/advisories?query=CVE-2026-137199) describe lotes de Windows; [el mantenedor de la imagen PostgreSQL](https://github.com/docker-library/postgres/issues/1405) atribuye CVE-2025-68121 a código TLS que `gosu` no usa. Son indicios para investigar y documentar, no excepciones aprobadas. Haría falta comprobar los binarios de las imágenes exactas, revisar la configuración Linux y fijar una fecha de retirada. El hallazgo de `libxml2` en Debian queda fuera de esta posible evaluación.
