---
name: tescha-practica
description: >
  Genera el Manual de Prácticas de Taller o Laboratorio del TESCHA (Tecnológico de Estudios
  Superiores de Chalco) en formato DOCX, replicando fielmente el formato institucional oficial:
  portada con tabla de datos, encabezado TESCHA, y todas las secciones reglamentarias
  (Datos Generales, Objetivo, Competencias, Requerimientos, Recursos Materiales y Técnicos,
  Marco Teórico, Desarrollo, Resultados, Conclusiones y Referencias).
  
  Usar SIEMPRE que el usuario mencione: "manual de prácticas", "formato de práctica",
  "llenar el formato TESCHA", "práctica de redes", "práctica de laboratorio TESCHA",
  o cuando suba un PDF/ODT con el formato del TESCHA y pida llenarlo con el contenido
  de una práctica. También aplica cuando el usuario diga "llena el manual", "completa
  el formato", o pida convertir instrucciones de práctica (PDF, texto) al formato Word
  institucional del TESCHA. No esperar a que el usuario diga explícitamente "skill" para activarla.
---

# Manual de Prácticas TESCHA — Generador DOCX

Genera el documento Word completo del Manual de Prácticas del TESCHA a partir del
contenido de una práctica (puede venir como PDF, ODT o texto). Sigue estos pasos en orden.

---

## Paso 1 — Leer el contenido de la práctica

Si el usuario subió un PDF con la práctica (instrucciones, fases, topología, etc.):
```bash
# El PDF ya está disponible en contexto como documento — leerlo directamente.
# Si no está en contexto, extraer texto:
pdftotext /mnt/user-data/uploads/<archivo>.pdf -
```

Si subió el formato ODT/PDF del TESCHA como referencia de estructura, ya conoces
la estructura (ver sección "Estructura del documento" abajo); no necesitas re-leerlo
cada vez.

---

## Paso 2 — Recopilar datos del estudiante

Extrae del PDF de práctica o pregunta al usuario si faltan:
- **Estudiante(s):** nombre(s) completo(s)
- **Fecha:** formato DD/MMM/AA (ej. 28/MAR/26)
- **Docente:** nombre completo con grado (ej. ING. JOSUÉ LÁZARO GAYTAN)
- **Tema / Título:** título de la práctica
- **Asignatura:** (ej. Redes de computadora)
- **Semestre:** (ej. 2026-1)
- **Número de práctica:** (ej. Práctica Tema 1)

---

## Paso 3 — Generar el DOCX

Lee primero `/mnt/skills/public/docx/SKILL.md` para las reglas de docx-js antes de escribir código.

Crea `/home/claude/practica_<tema>.js` con Node.js usando la librería `docx`.
El archivo de salida va a `/mnt/user-data/outputs/<nombre>.docx`.

Valida siempre con:
```bash
python /mnt/skills/public/docx/scripts/office/validate.py /mnt/user-data/outputs/<nombre>.docx
```

---

## Estructura del documento

El documento tiene **dos secciones** (dos bloques de propiedades de página):

### Sección 1 — Portada (sin encabezado)
- Título "DIVISIÓN DE INGENIERÍA EN SISTEMAS COMPUTACIONALES" (bold, 32pt, centrado)
- Nombre institucional "TECNOLÓGICO DE ESTUDIOS SUPERIORES CHALCO" (color verde #4CAF50, 28pt, centrado)
- Título "MANUAL DE PRÁCTICAS DE REDES DE COMPUTADORA" (bold, 36pt, centrado)
- Texto "DATOS:" (bold, 22pt)
- **Tabla de datos** (2 columnas: 6240 + 3120 DXA):
  - Fila 1: ESTUDIANTE(S) | FECHA
  - Fila 2: nombre del estudiante | fecha
  - Fila 3: DOCENTE: ... (span implícito, columna derecha vacía)
  - Fila 4: TEMA: ... (span implícito, columna derecha vacía)
- "Semestre XXXX-X" (28pt, centrado)

### Sección 2 — Cuerpo con encabezado

**Encabezado de página** (header): tabla de 3 columnas
- Col 1 (1500 DXA): "TESCHA" bold centrado
- Col 2 (5360 DXA): "DIVISIÓN DE INGENIERÍA EN SISTEMAS COMPUTACIONALES" + "MANUAL DE PRÁCTICAS DE LA ASIGNATURA REDES DE COMPUTADORA" (itálica)
- Col 3 (2500 DXA): vacía (reservada para imagen/número)

**Título de página**: "PRESENTACIÓN DE PRÁCTICAS DE TALLER O LABORATORIO" (bold, 28pt, centrado)

**Tabla encabezado de práctica** (3 columnas: 2000 + 5360 + 2000 DXA):
- Col 1: "TESCHA"
- Col 2: "INGENIERÍA EN SISTEMAS COMPUTACIONALES / PRÁCTICA TEMA N"
- Col 3: vacía

**Tablas de contenido** — todas con ancho total 9360 DXA, bordes `BorderStyle.SINGLE` negro:

| Tabla | Estructura |
|-------|-----------|
| DATOS GENERALES | 1 columna: ASIGNATURA + TÍTULO DE LA PRÁCTICA |
| OBJETIVO | 1 columna: encabezado / luego 2 columnas COMPETENCIAS |
| REQUERIMIENTOS | 1 columna: fórmulas/técnicas/recursos de hardware |
| RECURSOS | 2 columnas: MATERIALES \| TÉCNICOS/TECNOLÓGICOS |
| MARCO TEÓRICO | 1 columna: conceptos teóricos con bullets |
| DESARROLLO | 1 columna: fases numeradas con bullets y sub-bullets |
| RESULTADOS | 1 columna: observaciones + tabla comparativa si aplica |
| CONCLUSIONES | 1 columna: párrafos justificados |
| REFERENCIAS | 1 columna: lista con bullets, formato APA |

---

## Contenido estándar por sección

Ver `references/contenido_secciones.md` para guías detalladas de qué escribir en
cada sección según el tipo de práctica (redes, programación, bases de datos, etc.)

---

## Parámetros de formato

```
Página: US Letter (12240 × 15840 DXA)
Márgenes: top/bottom 1200 DXA, left/right 1080 DXA
Fuente: Arial
Tamaño por defecto: 20 (10pt) — textos de tabla
Títulos de sección: 22–28pt bold
Encabezado de página: 16pt
Espaciado párrafo: before 40 / after 40 (dentro de tablas)
Bordes de tabla: BorderStyle.SINGLE, size 6, color "000000"
Shading encabezados de tabla: fill "F2F2F2", type ShadingType.CLEAR
Bullets: LevelFormat.BULLET "•", indent left 540 hanging 270
Sub-bullets: "o", indent left 900 hanging 270
Numerados: LevelFormat.DECIMAL "%1.", indent left 540 hanging 270
```

---

## Reglas críticas

- **Nunca usar `\n`** dentro de TextRun — usar Paragraph separados
- **Nunca usar bullets unicode** (`•` literal) — usar `LevelFormat.BULLET` con numbering config
- **Siempre `ShadingType.CLEAR`**, nunca SOLID
- **Tablas: siempre `WidthType.DXA`**, nunca PERCENTAGE
- **Tablas: columnWidths + width en cada celda** deben cuadrar
- **Celdas: siempre `margins: { top:80, bottom:80, left:120, right:120 }`**
- **Tabla comparativa en Resultados**: úsala cuando la práctica involucre comparar dos dispositivos o tecnologías

---

## Referencia de archivos adicionales

- `references/contenido_secciones.md` — Guías de contenido por tipo de práctica
- `references/ejemplo_hub.md` — Ejemplo completo de la práctica de Hub vs Switch (Unidad 3, Práctica 1)
