# ADR 0003: separar borradores y publicaciones en Directus

**Estado:** aceptada para el MVP.

**Contexto:** en la prueba real, Directus 12 rechazó las reglas por fila y campo con `RESOURCE_RESTRICTED`. Estas reglas requieren una licencia que habilite permisos personalizados. Usar únicamente un filtro en Caddy no evitaría acceder a borradores desde la API del CMS.

**Decisión:** separar `noticias_borradores` (privada) y `noticias_publicadas` (sólo lectura pública), con publicación manual por revisores. Caddy consume exclusivamente la colección pública y fija los campos que devuelve. No se ignora el límite de licencia ni se modifica Directus.

**Consecuencias:** la colección pública no admite datos ni campos internos; todos sus campos son visibles desde Directus. Se añade un paso manual de revisión, pero los borradores no necesitan un filtro de seguridad para mantenerse privados. No se migra ni se expone la colección anterior automáticamente.
