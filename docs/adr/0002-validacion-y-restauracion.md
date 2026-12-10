# ADR 0002: validar cada cambio y restaurar fuera de la base activa

**Estado:** aceptada para el MVP.

**Decisión:** aplicar salud, reinicio, límites y rotación de logs en la base de Compose, también en desarrollo. Ejecutar Caddy con UID no root y dejar la inicialización de PostgreSQL al entrypoint de su imagen. Verificar las propiedades del Compose resuelto, no sólo su sintaxis. Bloquear secretos con Gitleaks y vulnerabilidades críticas con Trivy; informar también sobre las altas. Los escáneres se ejecutan en CI sin credenciales de despliegue.

**Recuperación:** validar el catálogo y restaurar en una base nueva de un entorno aislado. El script no sobrescribe bases y revoca el acceso de `PUBLIC` antes de permitir conexiones. CI comprueba los recuentos de borradores y publicaciones, el propietario de la tabla y el acceso denegado al rol de la API. El simulacro no reemplaza una restauración operativa con medios y la copia externa.

**Consecuencias:** los cambios que no pasen los controles quedan visibles como fallos. Si una imagen publicada contiene una vulnerabilidad crítica, actualizar o sustituir la imagen y documentar la resolución antes de liberar; no ocultarla con una excepción global.
