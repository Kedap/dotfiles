# Visuales técnicos: Silicon y Mermaid

Usa este flujo únicamente cuando una imagen o diagrama mejore la comprensión del reporte. El código fuente, la transcripción de ejecución y el archivo Mermaid siguen siendo los artefactos canónicos; las imágenes son evidencia o apoyo editorial.

## Reglas comunes

- Genera los visuales después de implementar y comprobar la solución.
- No inventes interfaces de terminal, comandos, salidas, tiempos, errores ni resultados. Redacta una transcripción exacta a partir de una ejecución real.
- Elimina o enmascara secretos, tokens, rutas personales y datos sensibles antes de generar una imagen. Indica cualquier redacción aplicada.
- Usa pocos visuales, con una función clara. Prefiere fragmentos relevantes en lugar de capturar archivos completos de muchas líneas.
- Conserva junto al proyecto el código, la transcripción UTF-8, los archivos `.mmd` y las imágenes exportadas.
- Numera y menciona cada visual en el texto: `Figura 1. ...`. Añade texto alternativo equivalente cuando el conector lo permita.
- No incrustes un visual en Google Docs hasta confirmar que el conector admite inserción y lectura de imágenes. Verifica el objeto mediante lectura y revisa la exportación PDF; no afirmes que quedó bien colocado basándote solo en una escritura exitosa.

## Código y evidencia de ejecución con Silicon

Silicon renderiza texto como imagen; **no compila ni ejecuta programas**. Separa siempre estos pasos:

1. Comprueba su disponibilidad con `command -v silicon` y registra `silicon --version`.
2. Ejecuta el programa con su runtime o CLI real.
3. Guarda en una transcripción el comando utilizado, `stdout`, `stderr` cuando exista y el código de salida. No corrijas ni embellezcas la salida dentro de la imagen.
4. Renderiza el código o la transcripción con Silicon.
5. Compara visual, archivo fuente y transcripción antes de incluirlos en Resultados.

Ejemplos adaptables:

```bash
mkdir -p evidencias
sed -n '1,18p' practica1.js > evidencias/practica1-L1-L18.js
silicon evidencias/practica1-L1-L18.js \
  -o evidencias/codigo-practica1-L1-L18.png \
  --window-title "practica1.js — líneas 1-18" \
  --line-offset 1 \
  --highlight-lines "7-12" \
  --background '#ffffff'

silicon evidencias/ejecucion.txt \
  -o evidencias/ejecucion.png \
  -l bash \
  --window-title "Ejecución verificada" \
  --background '#ffffff'
```

Usa `-l bash` para una transcripción de terminal: Silicon 0.5.2 no acepta `txt` como identificador de lenguaje y tampoco detecta automáticamente archivos `.txt`. `--highlight-lines` resalta pero no recorta el archivo; para fuentes largas, genera un fragmento exacto con `sed`, conserva el rango original en el nombre/título y usa `--line-offset`. Compara el fragmento con la fuente antes de insertarlo y no resaltes líneas solo por decoración. Si no existe el binario, conserva bloques monoespaciados y no instales software sin autorización.

### Legibilidad

- Evita imágenes extremadamente anchas o de más de unas decenas de líneas; divide por responsabilidad si hace falta.
- Conserva números de línea cuando la explicación los cite; usa `--no-window-controls` solo si mejora la claridad.
- No uses una captura Silicon como sustituto del archivo entregable ni como única evidencia de la ejecución.

## Diagramas con Mermaid

Elige el tipo mínimo que corresponda al contenido real:

- `flowchart`: algoritmo, validaciones o procedimiento
- `classDiagram`: clases, nodos y relaciones estructurales
- `sequenceDiagram`: intercambio entre componentes o actores
- `stateDiagram-v2`: estados y transiciones
- `erDiagram`: modelo de datos

Guarda el origen en un archivo `.mmd` y agrega accesibilidad:

```mermaid
flowchart TD
  accTitle: Evaluación recursiva del AST
  accDescr: El evaluador visita operandos, valida sus tipos y aplica el operador o devuelve un error semántico.

  A[Recibir nodo] --> B{¿Es hoja?}
  B -- Sí --> C[Devolver valor]
  B -- No --> D[Evaluar hijos]
  D --> E{¿Tipos válidos?}
  E -- Sí --> F[Aplicar operador]
  E -- No --> G[Reportar error semántico]
```

Antes de insertarlo:

1. Comprueba `mmdc` con `command -v mmdc` o usa una dependencia local ya instalada mediante `npx --no-install mmdc`.
2. Compila y detente si hay errores de sintaxis.
3. Conserva un SVG maestro y genera PNG a doble escala cuando Google Docs no admita el SVG.

```bash
mmdc -i evidencias/flujo.mmd -o evidencias/flujo.svg -b white
mmdc -i evidencias/flujo.mmd -o evidencias/flujo.png -b white -s 2
```

Si `mmdc` no está disponible, no descargues paquetes automáticamente. Entrega el `.mmd`, usa un bloque Mermaid como borrador verificable o solicita autorización para instalar el renderizador. No inventes componentes o relaciones para llenar espacio.

## Integración en el reporte

- Coloca el diagrama de solución en Desarrollo y la evidencia de terminal en Resultados; ubica el fragmento de código cerca de su explicación.
- Prepara primero el párrafo introductorio, un párrafo exclusivo para la figura y su leyenda.
- Inserta solo mediante mecanismos admitidos por Google Docs/Drive; vuelve a leer el documento y confirma que el objeto aparece en la sección correcta.
- Mantén la relación de aspecto y un ancho legible dentro de la celda existente. Si no puede verificarse la colocación, deja una marca explícita y reporta la limitación.
- Exporta a PDF y revisa recortes, resolución, contraste, saltos de página y texto ilegible.
