# Despliegue

## Arranque local

[Consulta los pasos detallados en el repositorio](https://github.com/urukaisk-maker/PulsoLocal/blob/master/docs/despliegue.md#arranque-local). El entorno completo requiere Docker Compose; la página pública sólo muestra la demostración.

<!-- solo-repo:start -->

Necesitas Docker Desktop (Windows/macOS) o Docker Engine con Compose v2 (Linux), unos 4 GB de RAM libres y un host `amd64` o con emulación configurada. En Windows usa una terminal Bash (por ejemplo, WSL con integración de Docker Desktop) para los scripts.

1. Clona `https://github.com/urukaisk-maker/PulsoLocal` y entra en la carpeta. Copia `install -m 600 .env.example .env`. Completa las variables obligatorias con credenciales únicas de prueba; `admin@example.test` sirve como correo ficticio. No hacen falta dominio ni ACME en dev.
2. Ejecuta `./scripts/compose.sh dev config -q` y `./scripts/compose.sh dev up -d --wait`. El wrapper aplica `docker/compose.base.yml` y `docker/compose.dev.yml`, y usa el proyecto `pulsolocal-dev`. Equivalente: `docker compose --env-file .env -p pulsolocal-dev -f docker/compose.base.yml -f docker/compose.dev.yml up -d --wait`.
3. Ejecuta `./scripts/compose.sh dev ps` y confirma que `gateway`, `directus` y `postgres` aparecen sanos. Abre la [portada](http://localhost:8080) y el [panel editorial](http://localhost:8081/admin). La [demo local](http://localhost:8080/?demo=1) funciona sin preparar colecciones en Directus.
4. Para probar publicaciones del backend, configura las colecciones con la [guía editorial](../config/directus/README.md). Genera `python3 scripts/seed-noticias.py > noticias-ejemplo.json` e impórtalo **una sola vez en una colección vacía**: en Directus, abre `noticias_publicadas` y elige **Importar** en la barra lateral. Comprueba el resultado en `http://localhost:8080/api/noticias`. Nunca importes la muestra en producción.
5. Para parar sin perder datos: `./scripts/compose.sh dev down`. No uses `-v`: elimina los volúmenes.

| Si falla | Qué revisar |
| --- | --- |
| Un puerto está ocupado | Cambia `WEB_PORT` o `CMS_PORT` en `.env` y usa el nuevo puerto en el navegador. No publiques PostgreSQL. |
| Un servicio se reinicia o no está sano | Ejecuta `./scripts/compose.sh dev logs --tail 100 gateway directus postgres`. No pegues credenciales ni datos reales. |
| Hay demo pero no publicaciones normales | Verifica la colección `noticias_publicadas`, su permiso anónimo de lectura y la importación. |
| La imagen no arranca en ARM | Configura emulación `amd64` o prueba en un host `amd64`. |

GitHub Actions comprueba el arranque de una instancia de pruebas, la publicación y la restauración. La ejecución en tu equipo y la importación manual deben verificarse por separado.

<!-- solo-repo:end -->

## GitHub Pages

[Portada de demostración](https://urukaisk-maker.github.io/PulsoLocal/). Pages sólo aloja HTML, CSS, JavaScript, imágenes y datos ficticios. No ejecuta contenedores y no se conecta al CMS. Las incidencias y las reseñas no están disponibles en la demo.

Para publicar: en **Settings → Pages → Build and deployment**, elige **GitHub Actions**. Restringe el entorno `github-pages` a `master`. El flujo **GitHub Pages** construye y adjunta un artefacto al PR; un push a `master` despliega. También permite relanzar desde `master` en **Actions**. Una vez publicado, verifica la portada, los filtros, la documentación y el diagrama de arquitectura.

Para compilar una copia estática, instala Python 3.11+, Node.js y las versiones de `requirements-docs.txt` con `python3 -m pip install -r requirements-docs.txt`. Ejecuta `./scripts/build-demo.sh`. El resultado queda en `site/`; el destino debe no existir para evitar copiar archivos de una compilación previa. La compilación verifica los recursos bajo `/PulsoLocal/` y rechaza URLs de desarrollo.

## Staging y producción en un VPS

[Guía operativa completa en el repositorio](https://github.com/urukaisk-maker/PulsoLocal/blob/master/docs/despliegue.md#staging-y-producción-en-un-vps).

<!-- solo-repo:start -->

Usa hosts `amd64` independientes para staging y producción (ambos usan los puertos 80 y 443 del host). Empieza en staging y sigue comprobando la [lista de seguridad](seguridad.md) antes de hacer público el CMS.

1. Configura dos nombres DNS diferentes por entorno para portal y CMS, ambos apuntando a su host. Abre 80/TCP y 443/TCP para ACME y las visitas al portal; 443/UDP es opcional para HTTP/3. Restringe SSH a la red de administración cuando sea posible.
2. Clona el repositorio y selecciona una revisión aprobada en el servidor. Copia `.env.example` a `.env.staging` o `.env.prod` con `install -m 600` y edita sus valores. Usa credenciales únicas por entorno; nunca copies la base de producción sin anonimización. Caddy necesita `WEB_HOST`, `CMS_HOST` y `ACME_EMAIL`, sin `https://` ni rutas en los nombres de host. En servidor se requiere una versión moderna de Docker Compose v2.
3. Para staging, ejecuta `./scripts/compose.sh staging config -q` y `./scripts/compose.sh staging up -d --wait`. Repite con `prod` tras aprobar el lanzamiento. La variable `PULSO_ENV_FILE` permite usar un archivo alternativo, por ejemplo uno aprovisionado en `/etc/pulsolocal/`. Si la shell ya exporta variables con estos nombres, Compose da prioridad a la shell; usa un entorno limpio y `config -q` para no imprimir secretos.
4. Comprueba el certificado HTTPS, el panel editorial, el listado público sin sesión y los borradores ocultos. Verifica que el firewall no publica `5432` ni `8055`, que no hay datos de demostración en Directus y que se restauró una copia en una instancia separada.
5. Haz y cifra una copia antes de actualizar. En el host de staging, selecciona la revisión nueva, ejecuta `./scripts/compose.sh staging pull` y `./scripts/compose.sh staging up -d --wait`, y prueba las migraciones. Repite en producción con aprobación. No hay despliegue automático configurado.

<!-- solo-repo:end -->

## GitHub Actions

`Validar Pulso Local` comprueba configuraciones y prueba publicación, permisos y restauración. `Lint y secretos` revisa los workflows y scripts y escanea el historial con Gitleaks. `Escanear imágenes` informa de vulnerabilidades altas y bloquea si encuentra alguna crítica; configura los checks requeridos en la protección de rama. Inicia Renovate desde su integración si se desea gestionar PR de dependencias. Las etiquetas `vX.Y.Z` generan una Release con notas automáticas, sin compilar imágenes. El changelog del repositorio se edita al preparar la versión.

La rama por defecto actual es `master`. Protégela con revisión y el check de validación. Si el equipo decide adoptar `main`, actualiza la configuración de GitHub como una tarea aparte. Crea los entornos `staging` y `production`; configura revisores requeridos, restricciones de origen y secretos antes de añadir trabajos de despliegue. No hay secretos de servidor ni acceso remoto aprovisionados por estos workflows.

## Reversión

Si el cambio no realizó migraciones incompatibles, vuelve a la revisión previamente aprobada y repite `pull` y `up -d --wait`. Si Directus aplicó migraciones incompatibles, no inicies una versión antigua sobre la base nueva: restaura la copia y verifica el resultado en paralelo antes de cambiar DNS o tráfico. Nunca uses `down -v` sobre el entorno con datos.
