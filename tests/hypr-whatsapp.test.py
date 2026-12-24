#!/usr/bin/python3
"""Buscador de chats con un árbol de accesibilidad y un reloj de mentira.

Las formas de las filas se copiaron de WhatsApp Web (diciembre de 2026).
"""
import importlib.util
import pathlib
import sys
import tempfile
import types

sys.dont_write_bytecode = True  # sin __pycache__ junto a los guiones
RUTA = pathlib.Path(__file__).parent.parent / "hypr/shell/bin/chat-whatsapp.py"
spec = importlib.util.spec_from_file_location("chat_whatsapp", RUTA)


class Nodo:
    def __init__(self, rol, tag, *hijos, txt="", id_=""):
        self.rol, self.tag, self.hijos, self.txt, self.id = rol, tag, hijos, txt, id_
        self.pulsado = False

    def __iter__(self): return iter(self.hijos)
    def __getitem__(self, i): return self.hijos[i]
    def get_child_count(self): return len(self.hijos)
    def get_role(self): return self.rol
    def get_attributes(self): return {"tag": self.tag, "id": self.id}
    def get_name(self): return self.txt
    def get_n_actions(self): return 1
    def get_action_name(self, _): return "clickAncestor"
    def do_action(self, _): self.pulsado = True
    def grab_focus(self): return True
    def is_editable_text(self): return True


class Campo(Nodo):
    def get_character_count(self): return len(self.txt)
    def delete_text(self, *_): self.txt = ""
    def get_state_set(self): return types.SimpleNamespace(contains=lambda _: True)

    def insert_text(self, _, texto, _largo):
        self.txt = texto
        return True


class Reloj:
    def __init__(self): self.t = 0
    def monotonic(self): return self.t
    def sleep(self, s): self.t += s


def cargar():
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    m.time = Reloj()
    m.texto = lambda n: n.txt
    return m


m = cargar()
R = m.R


def titulo(f):
    return next(n for n in f[0][0] if n.rol == R.TABLE_CELL)


def div(*hijos): return Nodo(R.SECTION, "div", *hijos)
def span(txt): return Nodo(R.SECTION, "span", txt=txt)
def seccion(nombre): return Nodo(R.TABLE_ROW, "div", Nodo(R.HEADING, "div", txt=nombre))


def fila(nombre, hondo=False, boton=False):
    titulo = div(div(div(span(nombre)))) if hondo else div(span(nombre))
    celda = Nodo(R.TABLE_CELL, "div", titulo, div(span("ayer")))
    antes = [Nodo(R.BUTTON, "button")] if boton else []
    return Nodo(R.TABLE_ROW, "div", Nodo(R.TABLE_CELL, "div", div(*antes, celda, div(span("hola")))))


def lateral(*filas, campo=None):
    tabla = Nodo(R.TABLE, "div", *filas)
    return Nodo(R.SECTION, "div", *([div(campo)] if campo else []),
                Nodo(R.SECTION, "div", div(div(tabla)), id_="pane-side"), id_="side")


def test_encuentra_las_dos_formas_de_fila():
    for forma in ({}, {"hondo": True}, {"boton": True}, {"hondo": True, "boton": True}):
        buena = fila("Ana López", **forma)
        assert m.coincidencia(lateral(seccion("Chats"), fila("Ana"), buena), "ana lópez") is buena, forma


def test_ignora_los_emoji_del_nombre():
    buena = fila("Ana \ufffc")
    assert m.coincidencia(lateral(seccion("Chats"), buena), "ana") is buena


def test_acepta_el_nombre_guardado_con_emoji():
    buena = fila("Ana \ufffc")
    assert m.coincidencia(lateral(seccion("Chats"), buena), "Ana ❤️") is buena
    assert m.coincidencia(lateral(seccion("Chats"), fila("\ufffc")), "❤️") is None, "sin letras no hay nombre"


def test_no_elige_si_hay_dos_iguales():
    assert m.coincidencia(lateral(seccion("Chats"), fila("Ana"), fila("Ana", hondo=True)), "Ana") is None


def test_no_elige_mensajes():
    assert m.coincidencia(lateral(seccion("Mensajes"), fila("Ana")), "Ana") is None


def test_esperar_tolera_el_redibujado():
    m = cargar()

    def lista():
        if m.time.t < 0.5:
            raise AttributeError("la fila ya no existe")
        return "lista"
    assert m.esperar(lista, 2) == "lista"


class Pagina:
    """WhatsApp de mentira: como el real, solo abre el chat al pulsar la celda del título."""

    def __init__(self, tarda_panel=0, tarda_lista=0, anterior=""):
        self.m = m = cargar()
        self.fila, self.orden, self.escrito = fila("Ana"), [], None
        self.campo = Campo(R.ENTRY, "input")
        self.editor = Nodo(R.ENTRY, "div", txt="Escribir un mensaje a " + anterior)
        self.editor.grab_focus = lambda: self.orden.append(self.editor.txt)
        vacio, lleno = lateral(campo=self.campo), lateral(seccion("Chats"), self.fila, campo=self.campo)
        insertar = self.campo.insert_text

        def escribir(*a):
            self.escrito = m.time.t
            return insertar(*a)
        self.campo.insert_text = escribir

        class Lado(Nodo):
            def __iter__(_):
                listo = self.escrito is not None and m.time.t >= self.escrito + tarda_lista
                return iter((lleno if listo else vacio).hijos)
        lado = Lado(R.SECTION, "div", id_="side")
        principal = Nodo(R.SECTION, "div", Nodo(R.LANDMARK, "footer", self.editor), id_="main")

        def panel(_, id_="side"):
            if m.time.t >= tarda_panel:
                if id_ == "side":
                    return lado
                if titulo(self.fila).pulsado and m.time.t >= self.pulsado_en + 0.5:
                    self.editor.txt = "Escribir un mensaje a Ana"
                return principal if titulo(self.fila).pulsado or anterior else None

        def pulsar(_):
            titulo(self.fila).pulsado, self.pulsado_en = True, m.time.t
        titulo(self.fila).do_action = pulsar
        m.panel, m.enfocar, m.activa = panel, lambda: {"address": "0x1", "pid": 7}, lambda _: True
        m.Atspi = types.SimpleNamespace(
            set_timeout=lambda *_: None, StateType=m.Atspi.StateType,
            get_desktop=lambda _: [None, types.SimpleNamespace(get_process_id=lambda: 7)])
        m.recordar = lambda _: None

    def abre(self, nombre="Ana"):
        self.m.buscar(nombre)
        return titulo(self.fila).pulsado


def test_abre_el_chat():
    assert Pagina().abre()


def test_deja_el_cursor_en_el_mensaje():
    p = Pagina()
    p.abre()
    assert p.orden == ["Escribir un mensaje a Ana"], p.orden
    assert p.campo.txt == "", "la búsqueda debe quedar limpia"


def test_no_pone_el_cursor_en_el_chat_anterior():
    for anterior in ("Luis", "Ana María"):
        p = Pagina(anterior=anterior)
        p.abre()
        assert p.orden == ["Escribir un mensaje a Ana"], p.orden


def test_insiste_si_el_buscador_no_toma_el_foco():
    p = Pagina()
    intentos = []
    p.campo.grab_focus = lambda: bool(intentos.append(1)) or True
    p.campo.get_state_set = lambda: types.SimpleNamespace(contains=lambda _: len(intentos) > 2)
    assert p.abre()


def test_espera_el_primer_arranque():
    # Medido: 8 s en caliente y más de 20 s tras encender el equipo.
    assert Pagina(tarda_panel=30).abre()


def test_espera_los_resultados_lentos():
    assert Pagina(tarda_lista=2).abre()


def test_recuerda_los_chats():
    m = cargar()
    with tempfile.TemporaryDirectory() as tmp:
        m.CHATS = pathlib.Path(tmp) / "hypr-rofi/chats"
        ana, luis = fila("Ana \ufffc"), fila("")
        titulo(ana)[0][0].get_name = lambda: "Ana ❤️"      # el atributo title conserva el emoji
        titulo(luis)[0][0].get_name = lambda: "Luis\tP"    # fila fuera de pantalla: sin texto
        m.recordar(lateral(ana, luis))
        assert m.CHATS.read_text() == "Ana ❤️\nLuis P\n", m.CHATS.read_text()
        assert m.CHATS.stat().st_mode & 0o777 == 0o600
        m.recordar(lateral(fila("Eva"), fila("Luis P")))
        assert m.CHATS.read_text() == "Eva\nLuis P\nAna ❤️\n", "los recientes primero, sin repetir"
        m.recordar(lateral(fila("Filtrada"), campo=Campo(R.ENTRY, "input", txt="fil")))
        assert "Filtrada" not in m.CHATS.read_text(), "con una búsqueda a medias no son los recientes"


def test_muestra_el_special_de_cada_perfil():
    for nombre in ("comunicacion", "communication"):  # lab y caelestia
        m = cargar()
        ordenes = []
        datos = {"clients": [{"class": "whatsapp", "mapped": True, "address": "0x1", "pid": 7,
                              "workspace": {"name": "special:" + nombre}}],
                 "monitors": [{"specialWorkspace": {"name": ""}}], "activewindow": {"address": "0x1"}}
        m.hypr, m.enviar = datos.get, ordenes.append
        m.enfocar()
        assert ordenes[0] == f'hl.dsp.workspace.toggle_special("{nombre}")', ordenes
        ordenes.clear()
        datos["monitors"][0]["specialWorkspace"]["name"] = "special:" + nombre
        m.enfocar()
        assert len(ordenes) == 1 and "focus" in ordenes[0], "no debe ocultarlo si ya se ve"


if __name__ == "__main__":
    fallos = 0
    for nombre, prueba in [(n, f) for n, f in globals().items() if n.startswith("test_")]:
        try:
            prueba()
            print("ok   ", nombre[5:])
        except Exception as exc:
            fallos += 1
            print("FAIL ", nombre[5:], type(exc).__name__, exc)
    raise SystemExit(bool(fallos))
