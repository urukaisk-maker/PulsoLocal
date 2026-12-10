# Configurar la publicación de noticias sin código

En **Ajustes → Modelo de datos**, crea `noticias` (nombre técnico exacto) con una clave primaria `id` de tipo entero autoincremental. Añade estos campos:

| Campo | Tipo | Configuración recomendada |
| --- | --- | --- |
| `titulo` | Cadena | Obligatorio |
| `resumen` | Texto | Obligatorio. Texto plano, sin HTML |
| `tipo` | Cadena | Desplegable con valores `noticia` y `aviso`; obligatorio |
| `barrio` | Cadena | Nombre de la zona; opcional |
| `fecha` | Fecha | Obligatoria; formato de salida `AAAA-MM-DD` |
| `estado` | Cadena | Desplegable con valores `borrador`, `publicado`, `archivado`; obligatorio; valor por defecto `borrador` |

En **Ajustes → Políticas de acceso → Public** (el nombre puede aparecer traducido):

1. Añade `noticias` y concede **sólo lectura con permisos personalizados**.
2. En el filtro de elementos, añade `estado` **es igual a** `publicado` (`{"estado":{"_eq":"publicado"}}`).
3. En permisos de campos, concede únicamente `id`, `titulo`, `resumen`, `tipo`, `barrio`, `fecha` y `estado`. El último es necesario para el filtro enviado por Caddy y no se incluye en la respuesta de la portada. No selecciones `*` ni concedas otras operaciones o colecciones.

Crea dos entradas: una en borrador y otra publicada. Abre `http://localhost:8080/api/noticias` en una ventana privada: `data` debe contener sólo la publicada. Comprueba también el acceso directo `http://localhost:8081/items/noticias` sin autenticar: nunca debe devolver borradores ni notas internas, aunque se consulte fuera de la portada.

Para el equipo editorial, crea cuentas personales. Separa la edición de borradores de la revisión/publicación mediante políticas: impide al rol editor modificar `estado`, fija `borrador` para nuevas entradas, y restringe su actualización a borradores. El rol de revisión modifica `estado` tras revisar. No des a los editores la política de administración.

Una vez aprobado el modelo, [exporta el esquema real](../../data/schema-snapshots/README.md). Los permisos no viajan en el snapshot del modelo: aplícalos y verifícalos por separado en cada entorno. No se importan datos ficticios en la base automáticamente.
