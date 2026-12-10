# Despliegue

## Staging y producción en un VPS

Usa hosts `amd64` independientes para staging y producción (ambos usan los puertos 80 y 443 del host). Empieza en staging y sigue comprobando la [lista de seguridad](seguridad.md) antes de hacer público el CMS.

1. Configura dos nombres DNS diferentes por entorno para portal y CMS, ambos apuntando a su host. Abre 80/TCP y 443/TCP para ACME y las visitas al portal; 443/UDP es opcional para HTTP/3. Restringe SSH a la red de administración cuando sea posible.
2. Clona el repositorio y selecciona una revisión aprobada en el servidor. Copia `.env.example` a `.env.staging` o `.env.prod` con `install -m 600` y edita sus valores. Usa credenciales únicas por entorno; nunca copies la base de producción sin anonimización. Caddy necesita `WEB_HOST`, `CMS_HOST` y `ACME_EMAIL`, sin `https://` ni rutas en los nombres de host. En servidor se requiere una versión moderna de Docker Compose v2.
3. Para staging, ejecuta `./scripts/compose.sh staging config -q` y `./scripts/compose.sh staging up -d --wait`. Repite con `prod` tras aprobar el lanzamiento. La variable `PULSO_ENV_FILE` permite usar un archivo alternativo, por ejemplo uno aprovisionado en `/etc/pulsolocal/`. Si la shell ya exporta variables con estos nombres, Compose da prioridad a la shell; usa un entorno limpio y `config -q` para no imprimir secretos.
4. Comprueba el certificado HTTPS, el panel editorial, el listado público sin sesión y los borradores ocultos. Verifica que el firewall no publica `5432` ni `8055`, que no hay datos de demostración en Directus y que se restauró una copia en una instancia separada.
5. Haz y cifra una copia antes de actualizar. En el host de staging, selecciona la revisión nueva, ejecuta `./scripts/compose.sh staging pull` y `./scripts/compose.sh staging up -d --wait`, y prueba las migraciones. Repite en producción con aprobación. No hay despliegue automático configurado.

## GitHub Actions

`Validar Pulso Local` comprueba configuraciones y prueba publicación, permisos y restauración. `Lint y secretos` revisa los workflows y scripts y escanea el historial con Gitleaks. `Escanear imágenes` informa de vulnerabilidades altas y bloquea si encuentra alguna crítica; configura los checks requeridos en la protección de rama. Inicia Renovate desde su integración si se desea gestionar PR de dependencias. Las etiquetas `vX.Y.Z` generan una Release con notas automáticas, sin compilar imágenes. El changelog del repositorio se edita al preparar la versión.

La rama por defecto actual es `master`. Protégela con revisión y el check de validación. Si el equipo decide adoptar `main`, actualiza la configuración de GitHub como una tarea aparte. Crea los entornos `staging` y `production`; configura revisores requeridos, restricciones de origen y secretos antes de añadir trabajos de despliegue. No hay secretos de servidor ni acceso remoto aprovisionados por estos workflows.

## Reversión

Si el cambio no realizó migraciones incompatibles, vuelve a la revisión previamente aprobada y repite `pull` y `up -d --wait`. Si Directus aplicó migraciones incompatibles, no inicies una versión antigua sobre la base nueva: restaura la copia y verifica el resultado en paralelo antes de cambiar DNS o tráfico. Nunca uses `down -v` sobre el entorno con datos.
