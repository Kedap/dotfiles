#!/usr/bin/env python3
"""Menú para agendar una reunión (lo abre agenda.sh).

La frase "Junta con Ana mañana a las 12pm por 1 hora" ya está escrita y se rellenan sus huecos:
Tab y Enter pasan al siguiente, Shift+Tab al anterior. Un hueco vacío toma lo que se ve en él,
que es lo que más usas. Al final se abre en Thunderbird, que pregunta en qué calendario va.
Si en el portapapeles hay un enlace https, va en el evento; Alt+E lo quita o lo repone.
"""
import collections
import datetime as dt
import html
import json
import os
import pathlib
import re
import subprocess
import sys
import time
import unicodedata
import uuid

DIAS = "lunes martes miercoles jueves viernes sabado domingo".split()
MESES = "enero febrero marzo abril mayo junio julio agosto septiembre octubre noviembre diciembre".split()
ENLACE = re.compile(r"https://[^\s<>\"']+")
MERIDIANO = r"(?:\s*(?P<{0}>[ap])\.?\s?m\b\.?)?"
HORA = re.compile(
    r"(?:\b(?:a|de)\s+las?\s+|\bde\s+)?\b(?P<h>\d{1,2}):(?P<m>\d\d)\b" + MERIDIANO.format("x")
    + r"(?:\s*(?:-|–|a(?:\s+las?)?)\s*(?P<h2>\d{1,2}):(?P<m2>\d\d)\b" + MERIDIANO.format("x2") + r")?(?:\s*h(?:rs?|oras)?\b\.?)?"
    + r"|\ba\s+las?\s+(?P<h3>\d{1,2})(?![\d/:])" + MERIDIANO.format("x3") + r"(?:\s*h(?:rs?|oras)?\b\.?)?"
    + r"|\b(?P<h4>\d{1,2})\s*(?:(?P<x4>[ap])\.?\s?m\b\.?|h(?:rs?|oras)?\b\.?)")
DURACION = re.compile(r"\b(?:por|durante)\s+(?:(?P<media>media\s+hora)|(?P<n>\d{1,3}|una?)\s*(?P<u>m(?:in(?:utos?)?)?|h(?:rs?|oras?)?)"
                      r"(?P<y>\s+y\s+media)?)\b\.?")
PARTE = re.compile(r"\b(?:de|en|por)\s+la\s+(manana|madrugada|tarde|noche)\b")
FECHA = re.compile(
    r"(?:\bel\s+)?(?:(?:proximo\s+)?\b(?P<dia>" + "|".join(DIAS) + r")\b,?\s*)?(?:"
    r"\b(?P<d>\d{1,2})/(?P<mes>\d{1,2})(?:/(?P<a>\d{4}|\d\d))?\b"
    r"|\b(?P<d2>\d{1,2})\s+(?:de\s+)?(?P<nombre>" + "|".join(f"{m[:3]}(?:{m[3:]})?" for m in MESES)
    + r")\b(?:\s+(?:de\s+)?(?P<a2>\d{4}))?)"
    r"|(?:\bel\s+)?(?:proximo\s+)?\b(?P<solo>" + "|".join(DIAS) + r")\b"
    r"|\b(?P<rel>pasado\s+manana|manana|hoy)\b")


class NoEntiendo(Exception):
    pass


def plano(s):
    """Minúsculas sin tildes, con la misma longitud que el original."""
    return "".join(unicodedata.normalize("NFD", c)[0].lower()[:1] or c for c in s)


def hora(h, m, x, parte):
    h, m = int(h), int(m or 0)
    if h > 23 or m > 59 or (x and not 1 <= h <= 12):
        raise NoEntiendo("Esa hora no existe")
    if x:
        return dt.time(h % 12 + (12 if x == "p" else 0), m)
    if parte in ("tarde", "noche") and h < 12:
        h += 12
    elif not parte and 1 <= h <= 6:
        h += 12  # "a las 4" es por la tarde; para la madrugada, "4 am"
    return dt.time(h, m)


def entender(texto, ahora):
    """texto → (título, inicio, fin); ahora lleva la zona horaria local."""
    texto = unicodedata.normalize("NFC", " ".join(texto.split()))

    def quitar(patron):
        nonlocal texto
        m = patron.search(plano(texto))
        if m:
            texto = texto[:m.start()] + " " + texto[m.end():]
        return m

    d = quitar(DURACION)
    minutos = 60
    if d:
        n = 1 if (d["n"] or "u")[0] == "u" else int(d["n"])
        minutos = 30 if d["media"] else n * (60 if d["u"][0] == "h" else 1) + (30 if d["y"] else 0)
        if not 0 < minutos <= 24 * 60:
            raise NoEntiendo("Esa duración no vale")
    parte = quitar(PARTE)
    parte = parte and parte[1]
    # La fecha va antes: así "28/12" y "28 de diciembre" no se confunden con una hora
    f = quitar(FECHA)
    t = quitar(HORA)
    if not t:
        raise NoEntiendo("Falta la hora: 16:30, 4 pm o «a las 4»")
    x = t["x"] or t["x3"] or t["x4"]
    if t["h2"] and not x and t["x2"]:  # "4:00 a 5:00 pm"; en "11:00 a 1:00 pm" empieza de mañana
        x = "a" if t["x2"] == "p" and int(t["h2"]) % 12 < int(t["h"]) % 12 else t["x2"]
    inicio = hora(t["h"] or t["h3"] or t["h4"], t["m"], x, parte)

    hoy = ahora.date()
    try:
        if not f:
            dia = hoy
        elif f["rel"]:
            dia = hoy + dt.timedelta({"h": 0, "m": 1, "p": 2}[f["rel"][0]])
        elif f["solo"]:
            dia = hoy + dt.timedelta((DIAS.index(f["solo"]) - hoy.weekday()) % 7)
        else:
            mes = int(f["mes"]) if f["mes"] else next(i for i, m in enumerate(MESES, 1) if m[:3] == f["nombre"][:3])
            año = f["a"] or f["a2"]
            dia = dt.date(int(año) % 100 + 2000 if año else hoy.year, mes, int(f["d"] or f["d2"]))
            if not año and dia < hoy:
                dia = dia.replace(year=hoy.year + 1)
            if f["dia"] and DIAS.index(f["dia"]) != dia.weekday():
                raise NoEntiendo(f"El {dia:%d/%m} no cae en {f['dia']}")
    except ValueError:
        raise NoEntiendo("Esa fecha no existe") from None

    def local(d, h):
        return dt.datetime.combine(d, h).replace(tzinfo=ahora.tzinfo) if ahora.tzinfo is dt.timezone.utc \
            else dt.datetime.combine(d, h).astimezone()

    ini = local(dia, inicio)
    if ini < ahora and (not f or f["solo"]):
        ini = local(dia + dt.timedelta(7 if f else 1), inicio)
    if ini < ahora:
        raise NoEntiendo("Esa hora ya pasó")
    if t["h2"]:
        fin = local(ini.date(), hora(t["h2"], t["m2"], t["x2"] or t["x"], parte))
        if fin <= ini:
            fin += dt.timedelta(1)
    else:
        fin = ini + dt.timedelta(minutes=minutos)
    titulo = re.sub(r"\s+", " ", texto).strip(" ,;:-–")
    titulo = re.sub(r"(?:\s+(?:el|a|de|para|con|por))+$", "", titulo, flags=re.I)
    return titulo or "Reunión", ini, fin


def ics(titulo, ini, fin, enlace, ahora):
    def utc(d):
        return d.astimezone(dt.timezone.utc).strftime("%Y%m%dT%H%M%SZ")

    def texto(s):
        return re.sub(r"([\\;,])", r"\\\1", s)

    lineas = ["BEGIN:VCALENDAR", "VERSION:2.0", "PRODID:-//dotfiles//agenda//ES", "BEGIN:VEVENT",
              f"UID:{uuid.uuid4()}", f"DTSTAMP:{utc(ahora)}", f"DTSTART:{utc(ini)}", f"DTEND:{utc(fin)}",
              f"SUMMARY:{texto(titulo)}"]
    if enlace:
        lineas += [f"LOCATION:{texto(enlace)}", f"DESCRIPTION:{texto(enlace)}"]
    lineas += ["END:VEVENT", "END:VCALENDAR"]
    salida = []
    for linea in lineas:  # como mucho 75 octetos por renglón, sin partir letras
        renglon = ""
        for c in linea:
            if len((renglon + c).encode()) > 74:
                salida.append(renglon)
                renglon = " "
            renglon += c
        salida.append(renglon)
    return "\r\n".join(salida) + "\r\n"



AQUI = pathlib.Path(__file__).resolve().parent
# Un "campo<TAB>valor" por línea; los últimos 500 deciden qué se propone
USO = pathlib.Path(os.environ.get("XDG_STATE_HOME") or pathlib.Path.home() / ".local/state") / "hypr-rofi/agenda"
CAMPOS = ["tipo", "nombre", "día", "hora", "duración"]
DE_FABRICA = {
    "tipo": ["Junta", "Llamada", "Demo", "Revisión"],
    "nombre": [],
    "día": ["hoy", "mañana", "pasado mañana", "lunes", "martes", "miércoles", "jueves", "viernes"],
    "hora": ["12pm", "9am", "10am", "11am", "1pm", "4pm", "5pm"],
    "duración": ["1 hora", "30 min", "45 min", "1 hora y media", "2 horas"],
}
EJEMPLO = "Ana"  # solo se ve mientras no haya nombres guardados; no cuenta como respuesta
QUEJAS = {
    "tipo": "Escribe qué es: Junta, Llamada…",
    "nombre": "Escribe con quién es",
    "día": "No entiendo el día: hoy, mañana, lunes, 28/12 o 28 de diciembre",
    "hora": "No entiendo la hora: 12pm, 16:30, 4 de la tarde o 10:00-10:30",
    "duración": "No entiendo la duración: 30 min, media hora o 1 hora y media",
}


def propuestas():
    try:
        lineas = USO.read_text(encoding="utf-8").splitlines()[-500:]
    except OSError:
        lineas = []
    usos = [tuple(x.split("\t", 1)) for x in reversed(lineas) if "\t" in x]  # a igual uso, lo más reciente
    veces = collections.Counter(usos)
    return {c: list(dict.fromkeys([v for (k, v), _ in veces.most_common() if k == c] + DE_FABRICA[c])) for c in CAMPOS}


def recordar(valores):
    USO.parent.mkdir(parents=True, exist_ok=True)
    fd = os.open(USO, os.O_WRONLY | os.O_CREAT | os.O_APPEND, 0o600)
    with open(fd, "a", encoding="utf-8") as f:
        for c, v in valores.items():
            if c != "día" or not re.search(r"\d", v):  # "28/12" no sirve la próxima vez
                f.write(f"{c}\t{v}\n")


def limpiar(campo, v):
    v = unicodedata.normalize("NFC", " ".join(v.split()))
    v = re.sub({"nombre": r"^con\s+", "hora": r"^a\s+las?\s+", "duración": r"^(por|durante)\s+"}.get(campo, "^$"), "", v, flags=re.I)
    return v + " min" if campo == "duración" and v.isdigit() else v


def vale(campo, v):
    p = plano(v)
    if campo == "día":
        return bool(FECHA.fullmatch(p))
    if campo == "hora":
        return bool(HORA.fullmatch(PARTE.sub("", "a las " + p).strip()))
    if campo == "duración":
        return bool(DURACION.fullmatch("por " + p))
    return bool(p)


def respuesta(campo, filas, i, texto, tab):
    """Lo que quiso decir: la fila que señaló o lo que escribió. None si no hay nada."""
    fila = filas[i] if 0 <= i < len(filas) else None
    if not texto.strip():
        return fila
    p = plano(limpiar(campo, texto))
    primera = next((f for f in filas if all(t in plano(f) for t in plano(texto).split())), None)
    if fila and fila != primera:  # se movió con las flechas
        return fila
    resto = plano(fila)[len(p):] if fila and plano(fila).startswith(p) else ""
    if resto and not (p[-1:].isdigit() and resto[0].isdigit()) and (tab or not vale(campo, limpiar(campo, texto))):
        return fila  # "lun" → "lunes", pero "1" no es "12pm"
    return limpiar(campo, texto)


def titular(tipo, nombre):
    return f"{tipo} conmigo" if plano(nombre) in ("conmigo", "mi", "yo") else f"{tipo} con {nombre}"


def rasi(s):
    # El salto importa: para rofi una cadena llega hasta la última comilla de la línea
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"\n'


def frase(valores, prop, activo):
    """Tema de rofi con la frase completa; el cuadro de escritura ocupa el hueco activo."""
    partes, tema = [], ""
    antes = {"nombre": "con", "hora": "a las", "duración": "por"}
    if plano(valores.get("nombre", "")) == "conmigo" and activo != "nombre":
        del antes["nombre"]
    for n, c in enumerate(CAMPOS):
        if c in antes:
            partes.append(f"textbox-fijo{n}")
            tema += f"textbox-fijo{n} {{ content: {rasi(antes[c])}; }} "
        sugerido = (prop[c] or [EJEMPLO])[0]
        if c == activo:
            partes.append("entry")
            ancho = max(len(valores.get(c, "")), len(sugerido), 8) + 4
            tema += f"entry {{ placeholder: {rasi(sugerido)}; width: {ancho}ch; }} "
        else:
            partes.append(f"textbox-hueco{n}")
            color = "@on-surface" if c in valores else "@acento"
            tema += f"textbox-hueco{n} {{ content: {rasi(valores.get(c, sugerido))}; text-color: {color}; }} "
    return tema + "inputbar { children: [ textbox-pacman, " + ", ".join(partes) + ", relleno ]; }"


def rofi(filas, tema, mensaje, filtro="", alto=1):
    """→ (código, índice, texto)"""
    r = subprocess.run(
        ["rofi", "-dmenu", "-i", "-format", "i f", "-p", "Agenda", "-markup-rows", "-eh", str(alto),
         "-theme", str(AQUI / "agenda.rasi"), "-theme-str", tema, "-mesg", mensaje, "-filter", filtro,
         "-kb-element-next", "", "-kb-element-prev", "", "-kb-custom-1", "Alt+e",
         "-kb-custom-2", "Tab", "-kb-custom-3", "ISO_Left_Tab,Shift+Tab"],
        input="\n".join(filas), stdout=subprocess.PIPE, text=True)
    i, _, texto = r.stdout.rstrip("\n").partition(" ")
    return r.returncode, int(i or -1), texto


def abrir(archivo):
    subprocess.Popen(["thunderbird", str(archivo)], start_new_session=True, stdin=subprocess.DEVNULL,
                     stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    # Thunderbird vive en un special: hay que enseñarlo, y puede tardar si estaba cerrado
    for _ in range(40):
        ventanas = json.loads(subprocess.check_output(["hyprctl", "clients", "-j"]))
        if any("thunderbird" in v["class"].lower() for v in ventanas):
            subprocess.run(["hyprctl", "dispatch", 'hl.dsp.focus({ window = "class:(?i).*thunderbird.*" })'],
                           stdout=subprocess.DEVNULL)
            return
        time.sleep(0.5)


def copiado():
    try:
        r = subprocess.run(["wl-paste", "--no-newline", "--type", "text"], capture_output=True, timeout=2)
    except (OSError, subprocess.TimeoutExpired):
        return ""
    m = ENLACE.search(r.stdout[:20000].decode(errors="replace"))
    return m[0].rstrip(".,;:)]") if m else ""


def principal():
    disponible = enlace = copiado()
    prop, valores, libre = propuestas(), {}, None
    lugar, queja = 1, ""  # empieza en el nombre; Shift+Tab vuelve a "Junta"
    while True:
        liga = f"Enlace: {html.escape(enlace)}" if enlace else "Sin enlace"
        if disponible:
            liga += " · <b>Alt+E</b> " + ("lo quita" if enlace else "lo pone")

        if lugar == len(CAMPOS):  # repaso
            completos = {c: valores.get(c) or prop[c][0] for c in CAMPOS if c != "nombre" or c in valores}
            try:
                ahora = dt.datetime.now().astimezone()
                if libre:
                    titulo, ini, fin = entender(libre, ahora)
                    if plano(titulo).split()[0] not in map(plano, prop["tipo"]):
                        titulo = titular(completos["tipo"], titulo)
                else:
                    titulo = titular(completos["tipo"], completos["nombre"])
                    _, ini, fin = entender("{día} a las {hora} por {duración}".format(**completos), ahora)
            except NoEntiendo as e:
                lugar, queja = (1 if libre else CAMPOS.index("día" if "fecha" in str(e) or "cae" in str(e) else "hora")), str(e)
                continue
            dia = f"{'lunes martes miércoles jueves viernes sábado domingo'.split()[ini.weekday()]} {ini.day} de {MESES[ini.month - 1]}"
            fila = f'<b>{html.escape(titulo)}</b>&#10;<span size="small" alpha="70%">{dia} · {ini:%H:%M}–{fin:%H:%M}&#10;{html.escape(enlace) or "Sin enlace"}</span>'
            tema = f"textbox-fijo0 {{ content: {rasi(libre)}; }} inputbar {{ children: [ textbox-pacman, textbox-fijo0, relleno ]; }}" \
                if libre else frase(completos, prop, None)
            rc, i, _ = rofi([fila], tema, "<b>Enter</b> la abre en Thunderbird · <b>Shift+Tab</b> corregir\n" + liga, alto=3)
            if rc == 0 and i == 0:
                archivo = pathlib.Path(os.environ["XDG_RUNTIME_DIR"]) / "agenda.ics"
                fd = os.open(archivo, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
                with open(fd, "w", encoding="utf-8", newline="") as f:
                    f.write(ics(titulo, ini, fin, enlace, ahora))
                if not libre:
                    recordar(completos)
                return abrir(archivo)
            if rc in (11, 12):
                lugar = 1 if libre else len(CAMPOS) - 1 if rc == 12 else 0
            elif rc == 10:
                enlace = "" if enlace else disponible
            elif rc:
                return rc
            continue

        campo = CAMPOS[lugar]
        puesto = libre if libre and campo == "nombre" else valores.get(campo, "")
        filas = list(dict.fromkeys(([puesto] if puesto else []) + prop[campo]))
        ayuda = f"<b>{html.escape(queja)}</b>" if queja else \
            "<b>Tab</b> siguiente · <b>Shift+Tab</b> anterior · <b>Enter</b> " + ("revisar" if lugar >= 3 else "siguiente")
        rc, i, texto = rofi([html.escape(f) for f in filas], frase(valores, prop, campo), ayuda + "\n" + liga, puesto)
        if rc == 10:
            enlace = "" if enlace else disponible
            if texto.strip():
                valores[campo] = limpiar(campo, texto)
            continue
        if rc not in (0, 11, 12):
            return rc
        queja = ""
        if rc == 12:
            if texto.strip() and vale(campo, limpiar(campo, texto)):
                valores[campo] = limpiar(campo, texto)
            lugar = max(lugar - 1, 0)
            continue
        v = respuesta(campo, filas, i, texto, rc == 11)
        libre = None
        if campo == "nombre" and v and HORA.search(plano(v)):  # la escribió de corrido
            libre, lugar = v, len(CAMPOS)
            continue
        if not v or not vale(campo, v):
            queja = QUEJAS[campo]
            if texto.strip():
                valores[campo] = " ".join(texto.split())
            continue
        valores[campo] = v
        lugar = len(CAMPOS) if campo == "hora" and rc == 0 else lugar + 1


if __name__ == "__main__":
    sys.exit(principal())
