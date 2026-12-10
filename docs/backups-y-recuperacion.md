# Copias y recuperación

## Alcance actual y objetivos

`backup-postgres.sh` produce un archivo lógico de PostgreSQL, con el esquema, datos, configuración editorial y permisos guardados en la base. **No** incluye los roles del clúster, archivos en `uploads`, claves de Caddy ni archivos de entorno. La política objetivo inicial es **RPO de 24 h** (copia diaria completada) y **RTO de 4 h** (por validar en un simulacro). No se garantiza recuperación a un punto en el tiempo: exige archivar WAL y probarlo. Para llegar a RPO de 1 h y RTO de 2 h, incorpora WAL/PITR y mide tiempos con un volumen de datos representativo.

| Datos | Frecuencia objetivo | Destino y retención objetivo |
| --- | --- | --- |
| PostgreSQL | Diaria y antes de actualizaciones | Copia cifrada en almacenamiento externo; 30 diarias + 6 mensuales |
| `uploads` (si se usa) | Coordinada con la base; detener escrituras durante la copia | Archivo cifrado, 30 días fuera del proveedor |
| Configuración | En cada cambio | Git sin secretos, secretos en almacén protegido, snapshot semanal del host si procede |
| TLS / Caddy | Antes de reinstalación o cambio de host | Proteger `caddy_data` como secreto o planificar la reemisión |

Configura en el VPS una tarea diaria para ejecutar el script y replicar la copia cifrada a otro proveedor. **No está automatizado** por este repositorio. Aplica la regla 3-2-1: tres copias totales, en dos soportes, con al menos una fuera del proveedor. Alerta si falta la copia diaria, vigila el espacio y verifica la retención. En caso de usar archivos, ninguna copia sólo de la base permite recuperar los medios: respalda y restaura ambos de forma coordinada.

```bash
./scripts/backup-postgres.sh prod /ruta/privada/backups
```

## Simulacro trimestral

Usa un host o una instancia **desechable y aislada** con la misma versión de Postgres y PostGIS. No restaures un volcado con datos personales en el desarrollo o staging compartidos. Aprovisiona el mismo rol `directus_app` con el Compose de destino, arrancando sólo el servicio `postgres`, y comprueba que está sano antes de restaurar. El siguiente comando valida el catálogo antes de crear una base nueva, no sobrescribe una existente y quita el permiso `CONNECT` a `PUBLIC` antes de abrir conexiones. Restaura sólo archivos de confianza: se ejecutan como administrador PostgreSQL.

```bash
./scripts/compose.sh dev up -d --wait postgres
./scripts/verificar-copia.sh dev /ruta/segura/copia.dump pulsolocal_restore
./scripts/compose.sh dev exec -T --user postgres postgres \
  psql -U postgres -d pulsolocal_restore -c 'SELECT (SELECT count(*) FROM noticias_borradores), (SELECT count(*) FROM noticias_publicadas);'
```

Si falla la restauración, la base nueva queda para diagnóstico; usa otro nombre permitido o elimina la base de prueba una vez revisada. Para un simulacro completo, concede `CONNECT` explícitamente al rol de Directus en esa base de prueba y conecta una instancia **aislada** a ella, recupera los archivos asociados si los hay y revisa acceso editorial, registros públicos e imágenes. No valides contraseñas de usuarios reales en un entorno compartido. Registra fecha, revisión, copia, tiempo, retraso de datos y resultado (sin secretos); elimina la copia de prueba según retención. En un incidente real, cambia tráfico sólo tras verificar la restauración, los permisos y la rotación de credenciales si procede.
