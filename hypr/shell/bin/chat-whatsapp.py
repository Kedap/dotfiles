#!/usr/bin/python3
"""Busca el nombre recibido por stdin en el perfil de WhatsApp de LibreWolf."""
import json
import pathlib
import subprocess
import sys
import time
import unicodedata
from collections import deque

import gi

gi.require_version("Atspi", "2.0")
from gi.repository import Atspi, GLib

R = Atspi.Role


def hypr(orden):
    return json.loads(subprocess.check_output(["hyprctl", orden, "-j"], timeout=3))


def enviar(accion):
    subprocess.run(["hyprctl", "dispatch", accion], check=True, stdout=subprocess.DEVNULL, timeout=3)


def esperar(obtener, segundos):
    fin = time.monotonic() + segundos
    while True:
        valor = obtener()
        if valor or time.monotonic() >= fin:
            return valor
        time.sleep(0.1)


def ventana():
    return next((v for v in hypr("clients") if v["class"] == "whatsapp" and v["mapped"]), None)


def enfocar():
    v = ventana()
    if not v:
        subprocess.Popen([pathlib.Path(__file__).with_name("whatsapp.sh")], start_new_session=True,
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        v = esperar(ventana, 12)
    if not v:
        raise RuntimeError("No pude abrir WhatsApp en LibreWolf.")
    especial = v["workspace"]["name"]
    if especial == "special:comunicacion" and not any(
        m["specialWorkspace"]["name"] == especial for m in hypr("monitors")
    ):
        enviar('hl.dsp.workspace.toggle_special("comunicacion")')
    enviar('hl.dsp.focus({window="address:' + v["address"] + '"})')
    if not esperar(lambda: activa(v), 1):
        raise RuntimeError("No pude enfocar la ventana de WhatsApp.")
    return v


def activa(v):
    return hypr("activewindow").get("address") == v["address"]


def encontrar(raiz, coincide, profundidad, omitir=()):
    cola = deque([(raiz, 0)])
    while cola:
        nodo, nivel = cola.popleft()
        if coincide(nodo):
            return nodo
        if nivel < profundidad and nodo.get_role() not in omitir:
            cola.extend((h, nivel + 1) for h in nodo if h)


def panel(app):
    doc = encontrar(app, lambda n: n.get_role() == R.DOCUMENT_WEB
                    and (n.get_document_attribute_value("DocURL") or "").startswith("https://web.whatsapp.com/"),
                    6, (R.DOCUMENT_WEB,))
    if doc:
        return encontrar(doc, lambda n: n.get_attributes().get("id") == "side", 8,
                         (R.TABLE, R.LIST, R.LANDMARK))


def buscador(lateral):
    # El editor de mensajes está en #main. Solo tocar el input de #side.
    return encontrar(lateral, lambda n: n.get_role() == R.ENTRY and n.is_editable_text()
                     and n.get_attributes().get("tag") == "input", 2, (R.TABLE, R.LIST))


def texto(n):
    return Atspi.Text.get_text(n, 0, -1)


def normalizar(nombre):
    return unicodedata.normalize("NFC", nombre.strip()).casefold()


def coincidencia(lateral, nombre):
    resultados = encontrar(lateral, lambda n: n.get_attributes().get("id") == "pane-side", 2)
    if not resultados:
        return
    tabla = encontrar(resultados, lambda n: n.get_role() == R.TABLE, 4)
    if not tabla:
        return
    elegida = None
    chats = False
    for fila in tabla:
        if fila.get_role() != R.TABLE_ROW or not fila.get_child_count():
            continue
        celda = fila[0]
        if celda.get_role() == R.HEADING:
            chats = normalizar(celda.get_name()) in ("chats", "contactos", "contacts", "grupos", "groups")
        elif chats and celda.get_role() == R.TABLE_CELL:
            # Solo el título de la primera columna, sin recorrer mensajes ni fechas.
            titulo = celda
            for _ in range(4):
                if not titulo.get_child_count():
                    break
                titulo = titulo[0]
            if titulo.get_attributes().get("tag") == "span" and normalizar(texto(titulo)) == normalizar(nombre):
                if elegida:
                    return
                elegida = fila
    return elegida


def buscar(nombre):
    Atspi.set_timeout(800, 1500)
    v = enfocar()
    escritorio = Atspi.get_desktop(0)
    app = esperar(lambda: next((a for a in escritorio if a.get_process_id() == v["pid"]), None), 4)
    if not app:
        raise RuntimeError("Cierra la ventana de WhatsApp y vuelve a abrirla desde el lanzador.")
    lateral = esperar(lambda: panel(app), 10)
    campo = lateral and esperar(lambda: buscador(lateral), 3)
    if not campo or not activa(v) or not campo.grab_focus():
        raise RuntimeError("Abre o desbloquea WhatsApp Web y vuelve a buscar.")
    # Al recibir foco, WhatsApp puede sustituir el input por otro.
    time.sleep(0.2)
    campo = buscador(lateral)
    if not campo or not campo.get_state_set().contains(Atspi.StateType.FOCUSED) or not activa(v):
        raise RuntimeError("No pude enfocar la búsqueda de chats.")
    if campo.get_character_count():
        campo.delete_text(0, campo.get_character_count())
        if not esperar(lambda: not texto(campo), 0.8):
            raise RuntimeError("No pude limpiar la búsqueda anterior.")
        campo = buscador(lateral)
    if not nombre:
        return
    if not campo or texto(campo) or not campo.insert_text(0, nombre, len(nombre.encode())):
        raise RuntimeError("No pude escribir en el buscador.")
    time.sleep(0.65)
    # No simular Enter. Si el resultado es ambiguo, dejar la lista para elegir.
    fila = coincidencia(lateral, nombre)
    if fila and activa(v) and texto(campo) == nombre and campo.get_state_set().contains(Atspi.StateType.FOCUSED):
        if fila.get_n_actions() and fila.get_action_name(0) in ("click", "clickAncestor"):
            fila.do_action(0)


if __name__ == "__main__":
    try:
        buscar(" ".join(sys.stdin.read().split()))
    except (RuntimeError, OSError, subprocess.SubprocessError, GLib.Error, IndexError, KeyError, AttributeError) as exc:
        aviso = str(exc) if isinstance(exc, RuntimeError) else "No pude completar la búsqueda en WhatsApp Web."
        subprocess.run(["notify-send", "-a", "WhatsApp", "WhatsApp", aviso])
        sys.exit(1)
