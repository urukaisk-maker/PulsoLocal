# Runbook de incidencias

1. **Confirmar alcance:** comprobar la portada y el CMS; `./scripts/compose.sh prod ps` y `./scripts/compose.sh prod logs --tail 100 gateway directus postgres`. Anota hora UTC y revisión; evita compartir datos personales o tokens.
2. **Portada funciona pero no hay noticias:** prueba la ruta pública de noticias y confirma que la colección `noticias_publicadas`, sus campos y la política Public coinciden con la guía. No amplíes permisos para resolver el problema.
3. **Falla el HTTPS:** comprueba DNS de ambos dominios, acceso a 80/443, validez del certificado y espacio libre en el volumen de Caddy. No desactives TLS como arreglo de producción.
4. **Base no disponible o disco lleno:** comprueba disco y logs de PostgreSQL. Conserva volúmenes y copias, limita escrituras y recupera en un entorno aislado si hay corrupción. Nunca ejecutes `down -v`.
5. **Copia fallida:** revisa error, espacio, última copia externa válida y RPO. Reintenta fuera de picos y confirma una restauración.
6. **Permisos o exposición indebidos:** revoca la política o aísla la ruta, preserva registros, rota credenciales si procede y notifica según el plan de respuesta y privacidad.

Pendiente: instrumentar señales de CPU, memoria, disco, latencia, errores 5xx, TLS y fallos de copia. Antes de anunciar un SLA, configura alertas de caída y verifica que llegan a la guardia; monitoriza el portal desde fuera del VPS.
