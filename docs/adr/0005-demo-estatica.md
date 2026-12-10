# ADR 0005: separar la demo estática de Docker

**Estado:** aceptada para el MVP.

GitHub Pages sirve exclusivamente el resultado de `build-demo.sh`, con una portada en modo demostración, datos ficticios y documentación MkDocs. No se publica la raíz del repositorio ni se consulta el backend. La generación usa rutas relativas y valida el sitio bajo `/PulsoLocal/`. Se publica un artefacto para revisar cada PR y sólo se despliega desde `master`.

El entorno Docker conserva su API de lectura y sus datos independientes. El fixture se comparte con la demo local, pero la importación a Directus es manual y sólo para bases de prueba. Mermaid se incluye como recurso local con versión fija. La documentación interna de configuración permanece en el repositorio; la compilación excluye los bloques marcados `solo-repo`.
