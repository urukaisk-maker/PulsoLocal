# Versionar el modelo

Tras configurar Directus, exporta un snapshot con la versión de la imagen fijada en Compose. Si no has cambiado el archivo de entorno, desde la raíz puedes ejecutar:

```bash
./scripts/compose.sh dev exec -T directus node cli.js schema snapshot --yes /tmp/schema.yaml
./scripts/compose.sh dev exec -T directus cat /tmp/schema.yaml > data/schema-snapshots/directus.yaml
```

No exportes credenciales, datos personales ni registros. El snapshot no reemplaza las copias y no incluye los permisos públicos. Comprueba el diff y prueba el esquema en un entorno vacío antes de trasladarlo. Consulta la [configuración editorial](../../config/directus/README.md).
