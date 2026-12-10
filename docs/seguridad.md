# Seguridad y privacidad

## Antes de abrir a Internet

- Restringe los puertos a HTTP/HTTPS y SSH administrativo. PostgreSQL no tiene `ports`; no añadas esa opción. Mantén el motor Docker y herramientas como Portainer fuera de Internet y administra el host por SSH con clave o VPN.
- Configura el dominio CMS, controla quién puede alcanzarlo (VPN o restricción de red cuando no se requiera acceso público), usa 2FA para administradores y revisores, y verifica login y cierre de sesión. Comprueba los límites de peticiones y ajusta protección perimetral por origen si hace falta; el MVP activa un límite global en Directus, no una protección por IP.
- Aplica la [política pública para noticias](../config/directus/README.md) y prueba con una sesión anónima el acceso a borradores y campos privados. Evalúa los permisos antes de habilitar cualquier formulario; CAPTCHA y moderación de entrada no están configurados.
- Protege `.env*` y las copias con permisos restrictivos; no ejecutes `compose config` sin `-q` en logs compartidos. El MVP usa inyección de variables de entorno desde un archivo restringido, no Docker Secrets; un administrador del host o del daemon puede inspeccionarlas. En marcha, cambiar el archivo no rota los usuarios de una base inicializada: actualiza las credenciales reales y sincroniza la configuración en una ventana controlada.
- Usa versiones de imagen revisadas y prueba nuevas revisiones en staging. Revisa los informes de Trivy y aprueba digests si vas a exigir artefactos inmutables. Directus se ejecuta como usuario no root de su imagen con raíz de sólo lectura; Caddy se ejecuta con UID no root, raíz de sólo lectura y sin capacidades, y PostgreSQL conserva los permisos que necesita el entrypoint para preparar el volumen y cambiar a su usuario de servicio. No se monta el socket de Docker.
- Revisa licencias y límites de uso de imágenes y herramientas de terceros, en particular Directus, antes de adoptar la configuración en una organización.

## España / Unión Europea

Antes de recoger datos personales, identifica responsable, finalidades, bases jurídicas, plazos de conservación, proveedores y transferencias. Prepara avisos de privacidad, aviso legal y procedimientos de acceso, rectificación y supresión; documenta los tratamientos. Confirma los requisitos de RGPD, LOPDGDD y LSSI con la persona responsable de privacidad. No publiques coordenadas de domicilios ni imágenes, matrículas o nombres sin necesidad y revisión. La portada no incorpora analítica ni cookies de sesión; el CMS sí utiliza autenticación. Reevalúa consentimiento y almacenamiento cuando añadas analítica, mapas, redes publicitarias o servicios externos. Usar una herramienta sin cookies no acredita por sí solo el cumplimiento.
