# Ejemplo de referencia — Práctica 1 Unidad 3: Hub vs Switch (Capa 1 vs Capa 2)

Este archivo documenta el caso completo resuelto para que sirva de referencia
en prácticas similares de redes en Cisco Packet Tracer.

---

## Datos del documento

| Campo | Valor |
|-------|-------|
| Asignatura | Redes de computadora |
| Título | Comportamiento de la capa 1 – Análisis del Hub (Capa 1) vs Switch (Capa 2) |
| Práctica | Tema 1 |
| Estudiante | Arellano Palacios Daniel |
| Fecha | 28/MAR/26 |
| Docente | ING. JOSUÉ LÁZARO GAYTAN |
| Semestre | 2026-1 |

---

## Estructura de redes

**Red A – Hub (Capa 1):**
- Hub-PT
- PC0: 192.168.1.10 / 255.255.255.0
- PC1: 192.168.1.11 / 255.255.255.0
- PC2: 192.168.1.12 / 255.255.255.0

**Red B – Switch (Capa 2, grupo de control):**
- Switch 2960
- PC3: 192.168.2.10 / 255.255.255.0
- PC4: 192.168.2.11 / 255.255.255.0
- PC5: 192.168.2.12 / 255.255.255.0

Cables: Copper Straight-Through en todas las conexiones.
Las dos redes NO están conectadas entre sí.

---

## Fases del desarrollo

1. **Armado y Direccionamiento** — topología física + configuración de IPs
2. **Flujo ciego del Hub** — ping PC0→PC2, Hub reenvía a todos, PC1 rechaza con "X" roja
3. **Colisión** — pings simultáneos PC0→PC2 y PC1→PC2, ícono de FUEGO en Hub
4. **Grupo de control** — ping PC3→PC5 por Switch, PC4 no recibe nada

---

## Tabla comparativa usada en Resultados

| Característica | Hub (Capa 1) | Switch (Capa 2) |
|----------------|--------------|-----------------|
| Capa OSI | Capa 1 (Física) | Capa 2 (Enlace) |
| Reenvío de trama | A todos los puertos (broadcast físico) | Solo al puerto de destino (unicast) |
| Dominio de colisión | Único para todos los puertos | Uno por cada puerto |
| Lee MAC de destino | No | Sí (tabla CAM) |
| Colisiones | Posibles (CSMA/CD) | Eliminadas |

---

## Conceptos del Marco Teórico

1. Modelo OSI y la Capa 1
2. Hub — repetidor multipuerto
3. Dominio de colisión
4. Colisión y CSMA/CD
5. Switch — Capa 2, tabla CAM
6. PDU (Protocol Data Unit)
7. Protocolo ICMP (Ping)

---

## Archivo generado

`Practica1_Unidad3_Hub_Capa1.docx`
