#!/usr/bin/env python3
"""Apps para apps.sh. "rofi -show drun" no sirve: ignora los botones del riel.

Sin argumentos lista "ID<TAB>fila de rofi"; con --abrir ID la abre.
"""
import collections
import os
import pathlib
import shlex
import subprocess
import sys

import gi

try:  # glib ≥ 2.80 separa lo de Unix
    gi.require_version("GioUnix", "2.0")
    from gi.repository.GioUnix import DesktopAppInfo
except (ValueError, ImportError):
    from gi.repository.Gio import DesktopAppInfo
from gi.repository import Gio, GLib


# Un ID por línea, uno por apertura: las últimas 300 deciden el orden
USO = pathlib.Path(os.environ.get("XDG_STATE_HOME") or pathlib.Path.home() / ".local/state") / "hypr-rofi/apps"


def usadas():
    try:
        return USO.read_text().split("\n")[-301:-1]
    except OSError:
        return []


def anotar(id_app):
    try:
        USO.parent.mkdir(parents=True, exist_ok=True)
        USO.write_text("".join(f"{i}\n" for i in [*usadas(), id_app]))
    except OSError:
        pass  # sin historial también se abren


def fila(app):
    detalle = app.get_generic_name() or app.get_description() or ""
    nombre, detalle = (
        GLib.markup_escape_text(" ".join(t.split())) for t in (app.get_display_name(), detalle)
    )
    if detalle and detalle.casefold() != nombre.casefold():
        detalle = f'&#10;<span size="small" alpha="70%">{detalle}</span>'
    else:
        detalle = ""
    icono = app.get_icon()
    return f"<b>{nombre}</b>{detalle}\0icon\x1f{icono.to_string() if icono else ''}"


def abrir(app):
    if app.get_boolean("Terminal"):  # glib no conoce kitty
        orden = [a for a in shlex.split(app.get_commandline()) if not a.startswith("%")]
        subprocess.Popen(["kitty", "-e", *orden], start_new_session=True)
    else:
        app.launch([], None)


if sys.argv[1:2] == ["--abrir"]:
    abrir(DesktopAppInfo.new(sys.argv[2]))
    anotar(sys.argv[2])
else:
    apps = [a for a in Gio.AppInfo.get_all() if a.should_show()]
    veces = collections.Counter(usadas())
    for a in sorted(apps, key=lambda a: (-veces[a.get_id()], a.get_display_name().casefold())):
        print(f"{a.get_id()}\t{fila(a)}")
