# Configurar la publicación de noticias sin código

En **Ajustes → Modelo de datos**, crea dos colecciones: `noticias_borradores` (privada) y `noticias_publicadas` (pública). En ambas usa una clave primaria `id` de tipo entero autoincremental y los siguientes campos:

| Campo | Tipo | Configuración recomendada |
| --- | --- | --- |
| `titulo` | Cadena | Obligatorio |
| `resumen` | Texto | Obligatorio. Texto plano, sin HTML |
| `tipo` | Cadena | Desplegable con valores `noticia` y `aviso`; obligatorio |
| `barrio` | Cadena | Nombre de la zona; opcional |
| `fecha` | Fecha | Obligatoria; salida `AAAA-MM-DD` |

Añade `nota_interna` sólo a la colección privada si el equipo la necesita. **Todo registro y campo que añadas a `noticias_publicadas` podrá ser leído directamente desde Directus**, incluso si Caddy no lo devuelve. Nunca añadas campos de moderación, datos personales ni relaciones privadas a la colección pública.

1. En **Ajustes → Políticas de acceso → Public**, concede **sólo lectura** en `noticias_publicadas`. No concedas permisos en `noticias_borradores` ni habilites escritura anónima.
2. Crea cuentas editoriales personales. Da a los redactores acceso sólo a sus tareas en `noticias_borradores`; únicamente los revisores pueden crear o eliminar entradas en `noticias_publicadas`. Tras aprobar un borrador, un revisor copia manualmente los cinco campos públicos en un registro nuevo. Para retirar una entrada, consérvala primero en la colección privada si hace falta y retírala sólo de la pública.
3. Verifica en una ventana privada que `http://localhost:8080/api/noticias` devuelve sólo la entrada publicada y que `http://localhost:8081/items/noticias_borradores` rechaza el acceso.

Directus 12 requiere una licencia con permisos personalizados para filtrar elementos y campos dentro de una colección. El MVP no depende de esa prestación. Si ya habías creado `noticias` siguiendo una revisión anterior, mantenla privada y revisa cada registro antes de copiarlo a `noticias_publicadas`; no des permisos públicos a la colección antigua.

Una vez aprobado el modelo, [exporta el esquema real](../../data/schema-snapshots/README.md). Los permisos no viajan en el snapshot: aplícalos y verifícalos por separado en cada entorno. No se importan datos ficticios automáticamente.
