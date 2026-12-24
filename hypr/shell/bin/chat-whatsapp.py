#!/usr/bin/python3
"""Abre el chat cuyo nombre llega por stdin en el perfil de WhatsApp de LibreWolf.

Con --recordar solo guarda los chats recientes, sin mostrar WhatsApp ni abrirlo.
"""
import json
import os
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
# Los nombres que lista comun/rofi/whatsapp.sh, uno por línea
CHATS = pathlib.Path(os.environ.get("XDG_STATE_HOME") or pathlib.Path.home() / ".local/state") / "hypr-rofi/chats"


def hypr(orden):
    return json.loads(subprocess.check_output(["hyprctl", orden, "-j"], timeout=3))


def enviar(accion):
    subprocess.run(["hyprctl", "dispatch", accion], check=True, stdout=subprocess.DEVNULL, timeout=3)


def esperar(obtener, segundos):
    fin = time.monotonic() + segundos
    while True:
        try:
            valor = obtener()
        except (AttributeError, IndexError, GLib.Error):
            valor = None  # la página se redibujó a media lectura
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
    # "comunicacion" en el lab y la lite, "communication" en caelestia.
    if especial.startswith("special:") and not any(
        m["specialWorkspace"]["name"] == especial for m in hypr("monitors")
    ):
        enviar(f'hl.dsp.workspace.toggle_special("{especial.removeprefix("special:")}")')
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


def panel(app, id_="side"):
    """La lista de chats (side) o el chat abierto (main)."""
    doc = encontrar(app, lambda n: n.get_role() == R.DOCUMENT_WEB
                    and (n.get_document_attribute_value("DocURL") or "").startswith("https://web.whatsapp.com/"),
                    6, (R.DOCUMENT_WEB,))
    if doc:
        return encontrar(doc, lambda n: n.get_attributes().get("id") == id_, 8,
                         (R.TABLE, R.LIST, R.LANDMARK))


def buscador(lateral):
    # El editor de mensajes está en #main. Solo tocar el input de #side.
    return encontrar(lateral, lambda n: n.get_role() == R.ENTRY and n.is_editable_text()
                     and n.get_attributes().get("tag") == "input", 2, (R.TABLE, R.LIST))


def texto(n):
    return Atspi.Text.get_text(n, 0, -1)


def normalizar(nombre):
    # WhatsApp dibuja los emoji como imágenes: en el texto queda U+FFFC (So). Se
    # comparan sin emoji ni marcas invisibles, como las que rodean a los teléfonos.
    limpio = "".join(" " if unicodedata.category(c) in ("So", "Sk", "Cf") else c
                     for c in nombre.replace("\ufe0f", ""))
    return unicodedata.normalize("NFC", " ".join(limpio.split())).casefold()


def filas(lateral):
    resultados = encontrar(lateral, lambda n: n.get_attributes().get("id") == "pane-side", 2)
    tabla = resultados and encontrar(resultados, lambda n: n.get_role() == R.TABLE, 4)
    return [f for f in tabla or () if f.get_role() == R.TABLE_ROW and f.get_child_count()]


def celda_titulo(fila):
    return next((n for n in fila[0][0] if n.get_role() == R.TABLE_CELL), None)


def titulo(fila):
    # Según el chat, el span está 2 o 4 niveles bajo su celda.
    n = celda_titulo(fila)
    while n and n.get_attributes().get("tag") != "span":
        n = n[0] if n.get_child_count() else None
    return n


def recordar(lateral):
    """Guarda los chats recientes, primero los últimos, para listarlos en rofi."""
    campo = buscador(lateral)
    if campo and texto(campo):
        return  # con una búsqueda a medias no son los recientes
    spans = [titulo(f) for f in filas(lateral) if f[0].get_role() == R.TABLE_CELL]
    # Fuera de la pantalla no hay texto, pero sí el atributo title, que además trae los emoji.
    vistos = [" ".join((s.get_name() or texto(s)).replace("\ufffc", "").split()) for s in spans if s]
    antes = CHATS.read_text().splitlines() if CHATS.exists() else []
    CHATS.parent.mkdir(parents=True, exist_ok=True)
    nuevo = CHATS.with_name(f"chats.{os.getpid()}")
    with open(os.open(nuevo, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600), "w") as f:
        f.writelines(f"{n}\n" for n in [*dict.fromkeys(filter(None, vistos + antes))][:100])
    nuevo.replace(CHATS)


def coincidencia(lateral, nombre):
    buscado = normalizar(nombre)
    elegida = None
    chats = False
    for fila in filas(lateral):
        celda = fila[0]
        if celda.get_role() == R.HEADING:
            chats = normalizar(celda.get_name()) in ("chats", "contactos", "contacts", "grupos", "groups")
        elif chats and celda.get_role() == R.TABLE_CELL:
            # Solo el título de la primera columna, sin recorrer mensajes ni fechas.
            span = titulo(fila)
            if buscado and span and normalizar(texto(span)) == buscado:
                if elegida:
                    return
                elegida = fila
    return elegida


def aplicacion(v):
    Atspi.set_timeout(800, 1500)
    escritorio = Atspi.get_desktop(0)
    return esperar(lambda: next((a for a in escritorio if a and a.get_process_id() == v["pid"]), None), 4)


def escribir_en(app, v, nombre):
    """Deja el cursor en el mensaje, solo cuando ya se ve ese chat y no el anterior."""
    def editor():
        chat = panel(app, "main")
        # Su etiqueta es "Escribir un mensaje a NOMBRE".
        return chat and encontrar(chat, lambda n: n.get_role() == R.ENTRY and n.is_editable_text()
                                  and normalizar(n.get_name() or "").endswith(normalizar(nombre)), 8, (R.TABLE, R.LIST))
    mensaje = esperar(editor, 4)
    if mensaje and activa(v):
        mensaje.grab_focus()


def buscar(nombre):
    v = enfocar()
    app = aplicacion(v)
    if not app:
        raise RuntimeError("Cierra la ventana de WhatsApp y vuelve a abrirla desde el lanzador.")
    # Tras encender el equipo, WhatsApp Web tarda más de 20 s en cargar los chats.
    lateral = esperar(lambda: panel(app), 45)
    if not lateral or not activa(v):
        raise RuntimeError("Abre o desbloquea WhatsApp Web y vuelve a buscar.")

    def enfocado():
        # Al recibir foco, WhatsApp puede sustituir el input por otro.
        c = buscador(lateral)
        return c if c.get_state_set().contains(Atspi.StateType.FOCUSED) else c.grab_focus() and None
    campo = esperar(enfocado, 2)
    if not campo or not activa(v):
        raise RuntimeError("No pude enfocar la búsqueda de chats.")
    if campo.get_character_count():
        campo.delete_text(0, campo.get_character_count())
        if not esperar(lambda: not texto(campo), 0.8):
            raise RuntimeError("No pude limpiar la búsqueda anterior.")
        campo = buscador(lateral)
        time.sleep(0.3)  # lo que tarda en volver la lista completa
    esperar(lambda: recordar(lateral), 0)
    if not nombre:
        return
    if not campo or texto(campo) or not campo.insert_text(0, nombre, len(nombre.encode())):
        raise RuntimeError("No pude escribir en el buscador.")
    time.sleep(0.65)  # hasta aquí la tabla mezcla la lista anterior con los resultados
    # No simular Enter. Si el resultado es ambiguo, dejar la lista para elegir.
    fila = esperar(lambda: coincidencia(lateral, nombre), 2.5)
    if fila and activa(v) and texto(campo) == nombre and campo.get_state_set().contains(Atspi.StateType.FOCUSED):
        # WhatsApp no atiende el clic sobre la fila entera, solo dentro de ella.
        celda = celda_titulo(fila)
        if celda.get_n_actions() and celda.get_action_name(0) in ("click", "clickAncestor"):
            celda.do_action(0)
            campo.delete_text(0, campo.get_character_count())
            escribir_en(app, v, nombre)


if __name__ == "__main__":
    if sys.argv[1:] == ["--recordar"]:
        v = ventana()
        app = v and aplicacion(v)
        esperar(lambda: recordar(panel(app)), 0)
        sys.exit()
    try:
        buscar(" ".join(sys.stdin.read().split()))
    except (RuntimeError, OSError, subprocess.SubprocessError, GLib.Error, IndexError, KeyError, AttributeError) as exc:
        aviso = str(exc) if isinstance(exc, RuntimeError) else "No pude completar la búsqueda en WhatsApp Web."
        subprocess.run(["notify-send", "-a", "WhatsApp", "WhatsApp", aviso])
        sys.exit(1)
