# Guía de contenido por sección y tipo de práctica

## OBJETIVO DE LA PRÁCTICA

Redactar en una oración el propósito central de la práctica. Debe responder:
¿qué va a analizar/configurar/implementar el estudiante y con qué fin?

Ejemplo (Hub vs Switch):
> "Analizar el comportamiento de un dispositivo puramente de Capa 1 (Hub) mediante
> la observación del flujo de datos (PDUs) en Cisco Packet Tracer."

---

## COMPETENCIAS ESPECÍFICAS

Son las habilidades técnicas concretas que el estudiante ejercita. Se listan con bullets.
Deben ser acciones medibles: configurar, asignar, verificar, implementar, analizar.

Prácticas de **redes / Packet Tracer**:
- Diseñar y construir una topología física en estrella / árbol / bus.
- Asignar direcciones lógicas (IP) y máscaras de subred.
- Configurar dispositivos intermediarios (Router, Switch, Hub).
- Verificar la comunicación mediante comandos como ping o tracert.
- Analizar PDUs en modo Simulación.

Prácticas de **programación**:
- Implementar [algoritmo/estructura] en [lenguaje].
- Depurar y corregir errores de compilación/ejecución.
- Documentar el código fuente según estándares.

Prácticas de **bases de datos**:
- Diseñar el modelo entidad-relación.
- Crear tablas e insertar registros en [SGBD].
- Ejecutar consultas SQL de selección, inserción y actualización.

---

## COMPETENCIAS GENÉRICAS

Son habilidades transversales: pensamiento crítico, trabajo en equipo, análisis.
Suelen ser 2–3 bullets más abstractos.

Ejemplos:
- Analizar el comportamiento de las redes de computadoras ante fallas físicas.
- Comprender y diferenciar conceptos de clasificación de redes y topologías.
- Identificar el dominio de colisión y sus implicaciones en el rendimiento.

---

## REQUERIMIENTOS (FÓRMULAS/TÉCNICAS/PROCESOS/PROCEDIMIENTOS)

Lista de materiales/dispositivos de la práctica. Organizar por red o área si aplica.

Para prácticas de **redes**:
- Listar dispositivos de cada red/área por separado (Red A, Red B, Área LAN, DMZ, etc.)
- Especificar modelos exactos (Hub-PT, Switch 2960, Router 1941, etc.)
- Indicar tipo de cable

Para prácticas de **programación**:
- Lenguaje y versión
- IDE o editor
- Librerías o frameworks necesarios

---

## RECURSOS MATERIALES

Al ser práctica virtual:
> "Al ser una práctica virtual, los recursos representados lógicamente en el lienzo son:"

Luego lista con bullets los dispositivos/entidades del simulador o entorno virtual.

Si es presencial, listar el equipo físico real disponible en el laboratorio.

---

## RECURSOS TÉCNICOS/TECNOLÓGICOS

Herramientas de software usadas:
- Herramienta de simulación: Cisco Packet Tracer / GNS3 / VirtualBox / etc.
- Herramientas internas: Command Prompt (ping, tracert), modo Simulation, etc.
- IDE / compilador si es programación
- SGBD si es bases de datos

---

## MARCO TEÓRICO

Define los conceptos clave necesarios para entender la práctica. Reglas:
- Cada concepto en un bullet con nombre en **negrita** seguido de definición.
- Mínimo 4–6 conceptos para prácticas de redes; 3–5 para programación.
- Usar lenguaje técnico pero claro.
- Incluir siempre el concepto central de la práctica + conceptos de apoyo.

### Conceptos frecuentes por tipo

**Redes – Capa 1 (Hub)**:
- Modelo OSI y la Capa 1 (Física)
- Hub (Concentrador) — repetidor multipuerto
- Dominio de colisión
- CSMA/CD
- Switch (Capa 2) — contraste
- PDU (Protocol Data Unit)
- Protocolo ICMP (Ping)

**Redes – Capa 2/3 (Switch/Router)**:
- Dirección MAC y tabla CAM
- Dirección IP y máscara de subred
- Segmentación de red y enrutamiento
- ARP (Address Resolution Protocol)
- Gateway / Puerta de enlace
- Encapsulamiento de datos

**Redes – Servicios (DNS, HTTP, DHCP)**:
- DNS (Sistema de Nombres de Dominio)
- HTTP / HTTPS
- DHCP
- TCP / Three-way handshake
- Servidor Web

---

## DESARROLLO

Describe paso a paso lo que se hizo. Organizar en **Fases numeradas** con título en negrita.

Estructura típica:
```
Fase 1: [Nombre] — setup, armado, configuración inicial
Fase 2: [Nombre] — ejecución principal, pruebas
Fase 3: [Nombre] — variante, caso de error, colisión, etc.
Fase 4: [Nombre] — comparación, grupo de control, validación
```

Dentro de cada fase:
- Párrafo introductorio de la fase
- Bullets con pasos específicos (qué se hizo, qué se configuró)
- Sub-bullets para detalles (IPs, comandos, valores)

---

## RESULTADOS

Describe lo que se observó al ejecutar la práctica. Reglas:
- Un resultado por cada fase o hallazgo importante
- Cada resultado con título en negrita + párrafo descriptivo
- Si hay comparación de dos tecnologías/dispositivos → incluir tabla comparativa

### Tabla comparativa (cuando aplica)

Columnas típicas: Característica | Dispositivo/Tech A | Dispositivo/Tech B

Filas frecuentes en prácticas de redes:
- Capa OSI
- Reenvío de trama
- Dominio de colisión
- Lee dirección MAC/IP
- Colisiones posibles
- Velocidad / Eficiencia

---

## CONCLUSIONES

2–4 párrafos justificados. Estructura sugerida:

1. **Párrafo 1** — Resumen de lo logrado (qué se comprendió o demostró)
2. **Párrafo 2** — Hallazgo principal (el fenómeno más importante observado)
3. **Párrafo 3** — Contraste o implicación (por qué importa en la práctica real)
4. **Párrafo 4** — Reflexión final sobre el modelo/concepto aprendido

---

## REFERENCIAS

Formato APA, bullets. Mínimo 2–4 fuentes relevantes.

Referencias frecuentes para redes:
- Tanenbaum, A. S., & Wetherall, D. (2011). *Redes de computadoras* (5a ed.). Pearson Educación.
- Forouzan, B. A. (2007). *Comunicación de datos y redes de computadoras* (4a ed.). McGraw-Hill.
- Cisco Networking Academy. (2024). *Cisco Packet Tracer: Guía del usuario*. Cisco Systems.
- Stallings, W. (2016). *Comunicaciones y redes de computadores* (10a ed.). Pearson.

Referencias para programación:
- Aho, A. V., Lam, M. S., Sethi, R., & Ullman, J. D. (2007). *Compiladores: Principios, técnicas y herramientas* (2a ed.). Pearson Educación.
- Louden, K. C. (2004). *Construcción de compiladores: Principios y práctica*. Thomson.
