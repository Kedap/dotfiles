#!/usr/bin/env python3
"""Pruebas de hypr/comun/rofi/agenda.py. Uso: python3 tests/hypr-agenda.test.py"""
import datetime as dt
import importlib.util
import pathlib
import sys

ruta = pathlib.Path(__file__).resolve().parent.parent / "hypr/comun/rofi/agenda.py"
sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location("agenda", ruta)
agenda = importlib.util.module_from_spec(spec)
spec.loader.exec_module(agenda)

AHORA = dt.datetime(2026, 12, 24, 11, 0, tzinfo=dt.timezone.utc)  # jueves

for texto, titulo, ini, fin in [
    ("Junta con Eva mañana 16:30", "Junta con Eva", "25 16:30", "25 17:30"),
    ("Junta mañana a las 4", "Junta", "25 16:00", "25 17:00"),
    ("Junta mañana a las 9 de la mañana", "Junta", "25 09:00", "25 10:00"),
    ("Demo hoy 4 pm", "Demo", "24 16:00", "24 17:00"),
    ("Demo hoy 4:15 p.m.", "Demo", "24 16:15", "24 17:15"),
    ("Demo 12 am", "Demo", "25 00:00", "25 01:00"),
    ("Demo pasado mañana 10:00-10:30", "Demo", "26 10:00", "26 10:30"),
    ("Demo mañana de 4:00 a 5:00 pm", "Demo", "25 16:00", "25 17:00"),
    ("Demo mañana 11:00 a 1:00 pm", "Demo", "25 11:00", "25 13:00"),
    ("Demo mañana 23:30", "Demo", "25 23:30", "26 00:30"),
    ("Revisión el lunes 10:00", "Revisión", "28 10:00", "28 11:00"),
    ("Junta jueves 12:00", "Junta", "24 12:00", "24 13:00"),
    ("Junta jueves 10:00", "Junta", "31 10:00", "31 11:00"),
    ("Junta miércoles 30/12 15:00", "Junta", "30 15:00", "30 16:00"),
    ("Cierre 28 de diciembre a las 5 de la tarde", "Cierre", "28 17:00", "28 18:00"),
    ("Sprint 2 mañana 16h", "Sprint 2", "25 16:00", "25 17:00"),
    ("Junta 10:00", "Junta", "25 10:00", "25 11:00"),  # ya pasó: mañana
    ("Junta conmigo hoy a las 12pm", "Junta conmigo", "24 12:00", "24 13:00"),
    ("Junta con Ana hoy a las 4 por 30 min", "Junta con Ana", "24 16:00", "24 16:30"),
    ("Junta con Ana hoy a las 4 por ", "Junta con Ana", "24 16:00", "24 17:00"),
    ("Junta mañana a las 10 por 1 hora y media", "Junta", "25 10:00", "25 11:30"),
    ("Junta mañana a las 16hrs durante 2h", "Junta", "25 16:00", "25 18:00"),
    ("Junta mañana 10:00 hrs por media hora", "Junta", "25 10:00", "25 10:30"),
    ("Junta mañana 9:00 por la noche", "Junta", "25 21:00", "25 22:00"),
    ("Junta con mañana 16:30", "Junta", "25 16:30", "25 17:30"),
    ("mañana 16:30", "Reunión", "25 16:30", "25 17:30"),
]:
    t, i, f = agenda.entender(texto, AHORA)
    assert (t, f"{i:%d %H:%M}", f"{f:%d %H:%M}") == (titulo, ini, fin), (texto, t, i, f)
assert agenda.entender("Junta 05/01 10:00", AHORA)[1].year == 2027

for mal in ("Junta mañana", "Junta hoy 25:00", "Junta hoy a las 4 por 0 min", "Junta 31/02 10:00", "Junta hoy 9:00", "Junta lunes 30/12 10:00", ""):
    try:
        raise AssertionError((mal, agenda.entender(mal, AHORA)))
    except agenda.NoEntiendo:
        pass

i = AHORA + dt.timedelta(1)
crudo = agenda.ics("Ñandú, a; b\\c " + "é" * 60, i, i, "https://x.mx/a,b", AHORA)
assert all(len(r.encode()) <= 75 for r in crudo.split("\r\n"))
junto = crudo.replace("\r\n ", "")
assert "SUMMARY:Ñandú\\, a\\; b\\\\c " + "é" * 60 in junto
assert "LOCATION:https://x.mx/a\\,b" in junto and "DTSTART:20261225T110000Z" in junto
r = agenda.respuesta
horas = ["12pm", "10am", "4pm"]
assert r("hora", horas, 0, "", True) == "12pm"  # vacío: lo que se ve
assert r("hora", horas, 2, "4", True) == "4pm" and r("hora", horas, 0, "1", True) == "1"
assert r("día", ["hoy", "lunes"], 1, "lun", False) == "lunes"  # así solo no se entiende
assert r("nombre", ["Juan Carlos"], 0, "Juan", False) == "Juan" and r("nombre", ["Juan Carlos"], 0, "Juan", True) == "Juan Carlos"
assert r("nombre", ["Ana", "Mariana"], 1, "ana", False) == "Mariana"  # bajó con la flecha
for campo, bien, mal in [("día", "28/12", "luego"), ("hora", "4 de la tarde", "tarde"), ("hora", "10:00-10:30", "10-"), ("duración", "media hora", "poco")]:
    assert agenda.vale(campo, bien) and not agenda.vale(campo, mal), campo
assert agenda.limpiar("duración", "30") == "30 min"
print("ok")
