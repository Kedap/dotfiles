---
name: formato-practicas
description: Convierte consignas escolares de prácticas (PDF, Google Docs o texto), código, ejecuciones y diagramas en reportes académicos en español dentro de una copia del formato institucional de Google Drive. Úsala cuando el usuario pida resolver, completar o dar formato a una práctica; no para ejercicios aislados que no requieran el reporte institucional.
---

# Formato de prácticas

Genera una entrega completa sin modificar nunca el documento plantilla. La fuente estructural canónica es este Google Doc:

- URL: `https://docs.google.com/document/d/1xajU9aMEkF8uGoJ1katcN4gfuOqHHaT8Lpj4B1WFQrU`
- ID: `1xajU9aMEkF8uGoJ1katcN4gfuOqHHaT8Lpj4B1WFQrU`

Lee [references/template-profile.md](references/template-profile.md) antes de preparar el reporte.

## Fuentes y autoridad

1. La consigna de la práctica determina qué se debe resolver y demostrar.
2. El código, las ejecuciones y las evidencias reales determinan los resultados.
3. El Google Doc canónico determina la estructura visual y el orden del reporte, no los datos académicos de una práctica nueva.
4. Las indicaciones explícitas del usuario prevalecen sobre valores de ejemplo presentes en la plantilla.

No copies como hechos actuales el nombre de la asignatura, docente, semestre, tema, número de práctica ni títulos de ejemplo de la plantilla sin comprobar que corresponden a la entrega.

## Flujo

### 0. Preflight de información faltante

Antes de crear la copia del formato, identifica qué datos institucionales y decisiones de entrega faltan. No los deduzcas de ejemplos de la plantilla ni del nombre del archivo.

- Si falta algún dato relevante, haz una sola pregunta consolidada antes de escribir en Google Drive. Solicita, según los campos que realmente existan en la plantilla: nombre(s) completo(s) del estudiante o integrantes, docente, asignatura, semestre/periodo, grupo, carrera, fecha de entrega y cualquier dato institucional adicional.
- Distingue datos obligatorios para la portada de datos opcionales. No retrases la resolución por un campo que la plantilla no utilice.
- Confirma en la conversación los valores recibidos antes de aplicarlos y conserva la ortografía, acentos y orden de los nombres tal como los proporcionó el usuario.
- No uses automáticamente la fecha actual, el nombre de la asignatura, el docente, el semestre ni otros valores de ejemplo. La fecha actual solo puede usarse si el usuario lo autoriza explícitamente.
- Si el usuario pide avanzar sin proporcionar un dato, acepta la entrega como borrador y marca el campo con `[PENDIENTE: dato]`; informa qué debe completar antes de entregar. No inventes ni dejes silenciosamente un valor de ejemplo.
- Si la petición es ambigua entre resolver la práctica y solo darle formato, pregunta también por el modo: `resolver y documentar`, `dar formato a una solución existente` o `revisar un reporte`.

### 1. Analizar la consigna

- Lee el PDF, Doc o texto completo, incluyendo tablas, código inicial, restricciones y salida esperada.
- Crea mentalmente una lista de obligaciones verificables: objetivo, tareas, archivos, ejemplos, pruebas y formato de salida.
- Revisa el código y otros archivos del proyecto antes de redactar. Si la práctica requiere código, impleméntalo y ejecútalo cuando el entorno lo permita.
- No inventes capturas, mediciones, salidas ni resultados. Usa una marca visible como `[PENDIENTE: evidencia de ejecución]` cuando falte evidencia esencial.

### 2. Resolver el contenido

- Produce primero una solución técnicamente correcta y compruébala.
- Conserva los archivos fuente de la práctica en el proyecto; el Google Doc es el informe, no el único lugar donde debe existir el código.
- Cuando el código, la salida o el flujo se beneficien de apoyo visual, sigue [references/technical-visuals.md](references/technical-visuals.md). Silicon y Mermaid son ayudas de presentación, no fuentes de verdad.
- Redacta en español claro, académico y específico para esta práctica.
- Explica el código por responsabilidades, funciones, decisiones y flujo; no repitas cada línea ni uses comentarios genéricos.
- La plantilla exige una explicación individual y advierte que no acepta comentarios iguales a otros compañeros o generados por IA. Entrega esa sección como borrador personalizado para que el estudiante la revise y reescriba con su propia comprensión; no afirmes que ya fue personalizada por él.

### 3. Preparar el documento

- Usa directamente las herramientas del plugin Google Drive/Docs.
- Lee la plantilla en vivo con `mcp__codex_apps__google_drive_get_document` y `mcp__codex_apps__google_drive_get_document_tables`; confirma el documento, la pestaña `t.0`, encabezados, tablas, imágenes y revisión actual.
- Crea una copia nativa con `mcp__codex_apps__google_drive_copy_file`. Nunca edites el ID canónico.
- Nombra la copia `Práctica <número> - <título breve>`; agrega el nombre del estudiante solo si el usuario lo proporcionó.
- Vuelve a leer la copia antes de su primera modificación y usa exclusivamente su ID en las escrituras posteriores.

### 4. Completar la copia

Completa o sustituye, según corresponda, estos campos sin alterar sus contenedores ni estilos:

1. portada: manual/asignatura, estudiante(s), fecha, docente, tema y semestre
2. encabezado institucional y rótulo `PRÁCTICA TEMA <número>`
3. datos generales: asignatura y título
4. objetivo de la práctica
5. competencias específicas y genéricas, solo cuando la consigna o una fuente autorizada las sustente
6. requerimientos y fórmulas/técnicas/procesos/procedimientos
7. recursos materiales y técnicos/tecnológicos
8. índice o esquema de secciones
9. marco teórico con citas en el texto
10. explicación individual del código
11. desarrollo
12. resultados
13. conclusiones
14. referencias en APA 7

Reglas de edición:

- Conserva portada, tablas, celdas combinadas, anchos, alturas mínimas, encabezados, logotipos, dibujos, márgenes y anexo APA.
- Inserta contenido dentro de las celdas existentes; no reconstruyas el documento desde cero.
- Muestra los datos desconocidos como `[PENDIENTE: dato]` en vez de adivinarlos.
- Evita `replaceAllText` para etiquetas o palabras que también aparecen en el anexo (por ejemplo, `REFERENCIAS`). Prefiere rangos de la celda objetivo; si un reemplazo global es imprescindible, comprueba que no haya afectado objetos, dibujos o imágenes fuera de la sección prevista.
- Al reemplazar rangos, trabaja de índices mayores a menores o vuelve a leer tras cada lote que cambie índices.
- Muestrea el estilo del texto vecino y conserva fuente, tamaño, alineación, negritas, listas y espaciado.
- Justifica por defecto el texto corrido del marco teórico, explicación, desarrollo, resultados, conclusiones y referencias narrativas mediante `updateParagraphStyle` con `alignment: "JUSTIFIED"`. Conserva alineación izquierda, centrada o derecha cuando corresponda a títulos, encabezados, portada, metadatos, listas nativas, fórmulas breves, pies de figura, código, capturas o elementos cuyo estilo institucional lo requiera.
- Usa `mcp__codex_apps__google_drive_batch_update_document` para las escrituras. Divide cambios grandes en lotes pequeños y verifica cada lote con lectura del conector.
- No borres el anexo institucional salvo petición explícita del usuario.

## Criterios de contenido

- **Objetivo:** verbo observable y correspondencia directa con la consigna.
- **Marco teórico:** conceptos realmente necesarios para comprender la práctica; citas autor-año y referencias APA 7 verificables. Prioriza documentación oficial, libros o artículos académicos. Nunca inventes una fuente.
- **Desarrollo:** procedimiento reproducible, construcción o implementación, decisiones relevantes y fragmentos de código legibles.
- **Resultados:** salida real, pruebas realizadas, errores previstos y comparación con el resultado esperado.
- **Conclusiones:** responde al objetivo y distingue lo comprobado de lo pendiente.
- **Código:** usa bloques monoespaciados o imágenes solo cuando puedan conservarse y verificarse en el documento. No conviertas todo el informe en capturas.
- **Visuales técnicos:** usa Silicon para fragmentos de código y transcripciones de una ejecución ya realizada; usa Mermaid para algoritmos, relaciones, secuencias o estados cuando el diagrama aporte información que el texto no comunica con igual claridad. Conserva siempre los archivos fuente.

## Verificación final

Antes de entregar:

1. confirma que el ID de la plantilla original no recibió escrituras
2. comprueba que la copia conserva una sola pestaña `t.0`, los seis bloques de tablas, encabezado, logotipos/dibujos y anexo
3. busca y corrige valores de ejemplo obsoletos, especialmente `REDES DE COMPUTADORA`, `PROGRAMACIÓN`, `Semestre 2026-1`, `PRÁCTICA TEMA 1` y `LENGUAJES Y AUTOMATAS II`, salvo que sean correctos para la práctica actual
4. verifica que cada obligación de la consigna aparece en el reporte o queda marcada como pendiente
5. ejecuta nuevamente el código y compara la salida con lo escrito en Resultados
6. verifica que cada imagen Silicon proviene del archivo o transcripción entregada y que cada diagrama Mermaid compila desde su archivo `.mmd`
7. exporta la copia a PDF y revisa visualmente páginas, tablas, saltos, imágenes, desbordamientos y texto cortado cuando las herramientas lo permitan
8. comprueba que los párrafos de texto corrido quedaron justificados y que no se justificaron por accidente código, listas, títulos, pies de figura, encabezados ni capturas
9. entrega el enlace de la copia, los archivos de código y `.mmd` creados, el resultado de las pruebas y una lista breve de datos/evidencias pendientes

## Interacción y salida de la skill

- La primera respuesta operativa debe ser un cuestionario breve y consolidado cuando existan datos faltantes; no hagas preguntas aisladas durante la edición.
- Cuando el usuario responda, resume los datos que se aplicarán y continúa sin volver a preguntar lo ya confirmado.
- La respuesta final debe separar claramente: enlace del documento, archivos locales, pruebas realizadas, validación de preservación y pendientes del estudiante.
