// La isla de un monitor. La ventana no cambia de tamaño: solo la píldora, y los
// clics fuera de ella pasan a lo que haya debajo.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets

PanelWindow {
    id: ventana

    required property var raiz
    readonly property bool aqui: screen.name === raiz.enfocada
    readonly property string panel: raiz.pantalla === screen.name ? raiz.abierto : ""
    readonly property string modo: raiz.nivel && aqui && !panel ? "nivel"
        : raiz.aviso && aqui ? "aviso" : panel || "reloj"
    readonly property bool esPanel: modo === "media" || modo === "historial" || modo === "controles"
    readonly property var cara: ({ reloj: vReloj, aviso: vAviso, media: vMedia, historial: vHistorial, controles: vControles, nivel: vNivel })[modo]
    // Con una sola acción, el clic es esa: así los avisos de los agentes llevan a su terminal
    readonly property var accion: {
        const a = modo === "aviso" ? raiz.aviso.actions : [];
        return a.find(x => x.identifier === "default") ?? (a.length === 1 ? a[0] : null);
    }
    readonly property bool agente: accion?.identifier === "go" // home/.local/bin/tmux-agent
    readonly property bool critica: modo === "aviso" && raiz.aviso.urgency === 2 && !agente // rojo: solo lo grave

    anchors.top: true
    implicitWidth: 520
    implicitHeight: 500
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "isla"
    // Sobre una app a pantalla completa solo se ven las notificaciones, el volumen y el brillo
    WlrLayershell.layer: modo === "aviso" || modo === "nivel" ? WlrLayer.Overlay : WlrLayer.Top
    WlrLayershell.keyboardFocus: esPanel ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    mask: Region { item: isla }

    HyprlandFocusGrab { // un clic fuera cierra el panel
        windows: [ventana]
        active: ventana.esPanel
        onCleared: ventana.raiz.abierto = ""
    }

    component Letra: Text {
        color: ventana.critica ? "#ffffff" : ventana.raiz.tema.texto
        font { family: "Google Sans Flex"; pixelSize: 15; weight: Font.Medium }
        elide: Text.ElideRight
        textFormat: Text.PlainText
    }
    component Dibujo: Image { // los iconos de la barra
        property string nombre
        source: "file://" + Quickshell.env("HOME") + "/.cache/hypr-shell/iconos/" + nombre + ".svg"
    }
    component Boton: Rectangle {
        id: boton
        property alias glifo: g.text
        property bool principal: false
        signal pulsado
        implicitWidth: 72; implicitHeight: 42
        radius: height / 2
        color: principal ? ventana.raiz.tema.acento : ventana.raiz.tema.alto
        scale: zona.pressed ? 0.92 : 1
        opacity: enabled ? (zona.containsMouse ? 0.85 : 1) : 0.4
        Behavior on scale { NumberAnimation { duration: 120 } }
        Text {
            id: g
            anchors.centerIn: parent
            font { family: "CaskaydiaCove Nerd Font Propo"; pixelSize: 21 }
            color: boton.principal ? ventana.raiz.tema.sobreAcento : ventana.raiz.tema.texto
        }
        MouseArea { id: zona; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: boton.pulsado() }
    }
    // Pac-Man es el control: se arrastra o se mueve con la rueda, y se come el camino
    component Nivel: Item {
        id: nivel
        property string dibujo
        property string nombre
        property color tono
        property real valor: 0       // de 0 a 1
        property bool apagado: false
        property bool elegido: false // con el teclado
        signal movido(real v)
        signal pulsado               // clic en el dibujo
        implicitHeight: 54
        readonly property real recorrido: camino.width - cabeza.width
        // Al arrastrar va pegado al puntero; lo demás llega con suavidad
        property real visto: valor
        Behavior on visto { enabled: !arrastre.pressed; NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

        Rectangle { anchors { fill: parent; margins: -8; topMargin: -4; bottomMargin: -4 } radius: 20; color: ventana.raiz.tema.alto; opacity: nivel.elegido ? 0.45 : 0; Behavior on opacity { NumberAnimation { duration: 120 } } }
        Dibujo {
            id: simbolo
            anchors { left: parent.left; leftMargin: 2; verticalCenter: camino.verticalCenter }
            nombre: nivel.dibujo
            sourceSize { width: 24; height: 24 }
            TapHandler { onTapped: nivel.pulsado() }
        }
        Letra {
            anchors { left: camino.left; leftMargin: 2; right: cifra.left; rightMargin: 12; top: parent.top }
            text: nivel.nombre; color: ventana.raiz.tema.suave; font.pixelSize: 13
        }
        Letra {
            id: cifra
            anchors { right: camino.right; rightMargin: 2; top: parent.top }
            text: Math.round(nivel.valor * 100) + " %"; font { pixelSize: 13; weight: Font.Bold; features: { "tnum": 1 } }
        }
        Item {
            id: camino
            anchors { left: simbolo.right; leftMargin: 14; right: parent.right; bottom: parent.bottom }
            height: 30
            opacity: nivel.apagado ? 0.4 : 1
            Rectangle { anchors.fill: parent; radius: height / 2; color: ventana.raiz.tema.alto }
            Rectangle { // lo comido
                width: cabeza.x + cabeza.width; height: parent.height; radius: height / 2
                color: Qt.alpha(nivel.tono, 0.3)
            }
            Repeater {
                model: 16
                Rectangle {
                    required property int index
                    readonly property bool ultima: index === 15
                    x: cabeza.width / 2 + nivel.recorrido * (index + 1) / 16 - width / 2
                    anchors.verticalCenter: parent.verticalCenter
                    width: ultima ? 9 : 4; height: width; radius: width / 2 // la última es la grande
                    color: "#fff0cc" // el de iconos/bolita.svg
                    visible: x > cabeza.x + cabeza.width - 7
                }
            }
            Item {
                id: cabeza
                x: nivel.recorrido * nivel.visto
                width: 30; height: 30
                readonly property bool cerrada: Math.floor(nivel.visto * 32) % 2 !== 0 // una vez por bolita
                Dibujo { anchors { fill: parent; margins: 3 } nombre: "pacman"; visible: !parent.cerrada; sourceSize { width: 48; height: 48 } }
                Dibujo { anchors { fill: parent; margins: 3 } nombre: "pacman-cerrado"; visible: parent.cerrada; sourceSize { width: 48; height: 48 } }
            }
            MouseArea {
                id: arrastre
                anchors { fill: parent; topMargin: -6; bottomMargin: -6 }
                cursorShape: Qt.PointingHandCursor
                preventStealing: true
                function llevar(x) { nivel.movido(Math.max(0, Math.min(1, (x - cabeza.width / 2) / nivel.recorrido))); }
                onPressed: e => llevar(e.x)
                onPositionChanged: e => { if (pressed) llevar(e.x); }
            }
        }
        // De 2 en 2 con la rueda; un panel táctil manda trozos más pequeños
        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: e => nivel.movido(Math.max(0, Math.min(1, nivel.valor + e.angleDelta.y / 120 * 0.02)))
        }
    }
    component NivelVolumen: Nivel {
        dibujo: apagado ? "volumen-mudo" : "volumen"
        nombre: apagado ? "Silenciado" : ventana.raiz.salida?.description || "Volumen"
        tono: ventana.raiz.tema.cielo
        valor: Math.min(1, ventana.raiz.audio?.volume ?? 0)
        apagado: ventana.raiz.audio?.muted ?? true
        onMovido: v => ventana.raiz.ponerVolumen(v)
        onPulsado: if (ventana.raiz.audio) ventana.raiz.audio.muted = !ventana.raiz.audio.muted
    }
    component NivelBrillo: Nivel {
        property string pantalla
        dibujo: "brillo"
        nombre: /^(eDP|LVDS|DSI)/.test(pantalla) ? "Laptop" : Quickshell.screens.find(s => s.name === pantalla)?.model || pantalla
        tono: ventana.raiz.tema.mantequilla
        onMovido: v => ventana.raiz.ponerBrillo(pantalla, v)
    }

    // Cada cara de la isla: se funde al entrar y al salir mientras la píldora cambia
    component Cara: Item {
        property bool visibleAhora: ventana.cara === this
        anchors.horizontalCenter: parent.horizontalCenter
        width: implicitWidth; height: implicitHeight
        opacity: visibleAhora ? 1 : 0
        scale: visibleAhora ? 1 : 0.94
        visible: opacity > 0
        enabled: visibleAhora
        Behavior on opacity { NumberAnimation { duration: 180 } }
        Behavior on scale { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
    }

    Rectangle {
        id: isla
        anchors.horizontalCenter: parent.horizontalCenter
        y: 8
        width: ventana.cara.implicitWidth
        height: ventana.cara.implicitHeight
        radius: Math.min(height / 2, 28)
        color: ventana.critica ? ventana.raiz.tema.error : ventana.agente ? Qt.tint(ventana.raiz.tema.fondo, Qt.alpha(ventana.raiz.tema.lila, 0.18)) : ventana.raiz.tema.fondo
        clip: true
        focus: true
        Keys.onEscapePressed: ventana.raiz.abierto = ""
        Keys.onPressed: e => { if (ventana.modo === "controles") vControles.tecla(e); }
        // Curva "expressive" de Material 3: se pasa un poco y vuelve
        Behavior on width { NumberAnimation { duration: 420; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.38, 1.21, 0.22, 1, 1, 1] } }
        Behavior on height { NumberAnimation { duration: 420; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.38, 1.21, 0.22, 1, 1, 1] } }
        Behavior on color { ColorAnimation { duration: 250 } }

        // --- reloj y canción ---
        Cara {
            id: vReloj
            implicitWidth: filaReloj.implicitWidth + 36
            implicitHeight: 38
            Row {
                id: filaReloj
                anchors.centerIn: parent
                spacing: 16
                Row {
                    spacing: 8
                    Letra { text: Qt.formatTime(ventana.raiz.ahora, "HH:mm"); font { pixelSize: 16; weight: Font.Bold } }
                    Letra { text: ventana.raiz.ahora.toLocaleDateString(Qt.locale(), "ddd d MMM"); font.pixelSize: 16 }
                    Text {
                        visible: ventana.raiz.silencio
                        text: "󰂛"; color: ventana.raiz.tema.suave
                        font { family: "CaskaydiaCove Nerd Font Propo"; pixelSize: 16 }
                    }
                    TapHandler { onTapped: ventana.raiz.abrir("historial", ventana.screen.name) }
                }
                Row {
                    visible: ventana.raiz.reproductor !== null
                    spacing: 7
                    opacity: ventana.raiz.reproductor?.isPlaying ? 1 : 0.55
                    Dibujo {
                        nombre: "musica"
                        sourceSize { width: 19; height: 19 }
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Letra { text: ventana.raiz.reproductor?.trackTitle ?? ""; width: Math.min(implicitWidth, 210) }
                    TapHandler { onTapped: ventana.raiz.abrir("media", ventana.screen.name) }
                    TapHandler { acceptedButtons: Qt.MiddleButton; onTapped: ventana.raiz.reproductor?.togglePlaying() }
                }
            }
        }

        // --- notificación ---
        Cara {
            id: vAviso
            // Guarda la última para que no se vacíe mientras se desvanece
            property var n: null
            readonly property var nueva: ventana.raiz.aviso
            property string titulo: ""
            property string texto: ""
            property string imagen: ""
            property bool agente: false
            readonly property bool espera: n?.urgency === 2 // no caduca: espera un clic
            function leer() {
                if (!nueva) return;
                n = nueva; titulo = n.summary; imagen = ventana.raiz.icono(n); agente = ventana.agente;
                texto = n.body.replace(/<[^>]*>/g, "").replace(/\s+/g, " ").trim();
                if (ventana.aqui) { plazo.interval = duracion; plazo.restart(); }
                cruce.restart();
            }
            onNuevaChanged: leer()
            Component.onCompleted: leer()
            Connections { target: vAviso.nueva; function onSummaryChanged() { vAviso.leer(); } function onBodyChanged() { vAviso.leer(); } }

            readonly property int duracion: n?.expireTimeout > 0 ? n.expireTimeout : n?.urgency === 0 ? 3000 : 6000
            implicitWidth: 440
            implicitHeight: Math.max(62, filaAviso.implicitHeight + 24) + (carril.visible ? 14 : 0)
            RowLayout {
                id: filaAviso
                anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; verticalCenterOffset: carril.visible ? -7 : 0; leftMargin: 18; rightMargin: vAviso.agente ? 12 : 20 }
                spacing: 14
                Dibujo { visible: vAviso.agente; nombre: "robot"; sourceSize { width: 36; height: 36 } }
                ClippingRectangle {
                    visible: vAviso.imagen !== "" && !vAviso.agente
                    implicitWidth: 38; implicitHeight: 38; radius: 11
                    color: "transparent"
                    Image { anchors.fill: parent; source: vAviso.imagen; fillMode: Image.PreserveAspectCrop; sourceSize { width: 76; height: 76 } }
                }
                ColumnLayout {
                    spacing: 1
                    Letra { Layout.fillWidth: true; text: vAviso.titulo; font.weight: Font.Bold; color: vAviso.agente ? ventana.raiz.tema.lila : ventana.critica ? "#ffffff" : ventana.raiz.tema.texto }
                    Letra {
                        Layout.fillWidth: true
                        visible: text !== ""
                        text: vAviso.texto
                        color: ventana.critica ? "#ffffff" : ventana.raiz.tema.suave
                        font.pixelSize: 14; wrapMode: Text.Wrap; maximumLineCount: 3
                    }
                }
                Letra { visible: ventana.raiz.cola.length > 1; text: "+" + (ventana.raiz.cola.length - 1); color: ventana.raiz.tema.suave; font.pixelSize: 13 }
                Rectangle { // el clic en cualquier parte hace lo mismo: esto dice qué
                    visible: vAviso.agente
                    implicitWidth: 58; implicitHeight: 36; radius: 18
                    color: ventana.raiz.tema.lila
                    Letra { anchors.centerIn: parent; text: "Ir"; color: ventana.raiz.tema.superficie; font.weight: Font.Bold }
                }
            }
            // Pac-Man se come el tiempo que le queda al aviso. Si es un agente que
            // espera, no hay tiempo: persigue una vez a un fantasma y se van los dos.
            Item {
                id: carril
                property real avance: 0
                readonly property int bolitas: 22
                readonly property real paso: width / bolitas
                readonly property real cabeza: avance * (width + 60) - 10
                visible: !vAviso.espera || (vAviso.agente && avance < 1)
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 22; rightMargin: 22; bottomMargin: 7 }
                height: 14
                clip: true
                NumberAnimation on avance { id: cruce; from: 0; to: 1; duration: vAviso.espera ? 3200 : vAviso.duracion; paused: running && encima.hovered && !vAviso.espera }
                Repeater {
                    model: carril.bolitas
                    Rectangle {
                        required property int index
                        x: (index + 0.5) * carril.paso - 2; anchors.verticalCenter: parent.verticalCenter
                        width: 4; height: 4; radius: 2
                        color: "#fff0cc" // el de iconos/bolita.svg
                        visible: x > carril.cabeza + 6
                    }
                }
                Dibujo { nombre: "asustado-1"; visible: vAviso.espera; x: carril.cabeza + 26; width: 14; height: 14; sourceSize { width: 28; height: 28 } }
                Item {
                    x: carril.cabeza - 7; width: 14; height: 14
                    // Abre y cierra la boca una vez por bolita
                    readonly property bool cerrada: Math.floor(2 * carril.cabeza / carril.paso) % 2 !== 0
                    Dibujo { anchors.fill: parent; nombre: "pacman"; visible: !parent.cerrada; sourceSize { width: 28; height: 28 } }
                    Dibujo { anchors.fill: parent; nombre: "pacman-cerrado"; visible: parent.cerrada; sourceSize { width: 28; height: 28 } }
                }
            }
            HoverHandler {
                id: encima
                // Con el puntero encima no se va; al quitarlo sigue con lo que le quedaba
                onHoveredChanged: {
                    if (hovered) { plazo.stop(); return; }
                    plazo.interval = Math.max(600, (1 - carril.avance) * vAviso.duracion); plazo.start();
                }
            }
            // Clic: la acción de la app, si tiene; si no, la descarta. Clic derecho: descartarla.
            TapHandler {
                onTapped: {
                    const n = ventana.raiz.aviso, a = ventana.accion;
                    if (a) a.invoke(); else n?.dismiss();
                    if (a && ventana.raiz.aviso === n) n.dismiss();
                }
            }
            TapHandler { acceptedButtons: Qt.RightButton; onTapped: ventana.raiz.aviso?.dismiss() }
        }
        Timer {
            id: plazo
            onTriggered: if (ventana.raiz.aviso && !vAviso.espera) ventana.raiz.aviso.expire()
        }

        // --- multimedia ---
        Cara {
            id: vMedia
            readonly property var p: ventana.raiz.reproductor
            onPChanged: if (!p && ventana.raiz.abierto === "media") ventana.raiz.abierto = ""
            implicitWidth: 440
            implicitHeight: 156
            RowLayout {
                anchors { fill: parent; margins: 18 }
                spacing: 18
                ClippingRectangle {
                    implicitWidth: 120; implicitHeight: 120; radius: 22
                    color: ventana.raiz.tema.alto
                    Text { anchors.centerIn: parent; text: "󰝚"; color: ventana.raiz.tema.suave; font { family: "CaskaydiaCove Nerd Font Propo"; pixelSize: 40 } }
                    Image { anchors.fill: parent; source: vMedia.p?.trackArtUrl ?? ""; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize { width: 240; height: 240 } }
                }
                ColumnLayout {
                    spacing: 2
                    Letra { Layout.fillWidth: true; text: vMedia.p?.trackTitle ?? ""; font { pixelSize: 17; weight: Font.Bold } }
                    Letra { Layout.fillWidth: true; text: vMedia.p?.trackArtist ?? ""; color: ventana.raiz.tema.suave }
                    Rectangle {
                        Layout.fillWidth: true; Layout.topMargin: 8; Layout.bottomMargin: 10
                        implicitHeight: 4; radius: 2; color: ventana.raiz.tema.alto
                        visible: (vMedia.p?.length ?? 0) > 0
                        Rectangle {
                            height: parent.height; radius: 2; color: ventana.raiz.tema.acento
                            width: parent.width * Math.min(1, (vMedia.p?.position ?? 0) / Math.max(1, vMedia.p?.length ?? 1))
                        }
                        // position no avisa sola: se pregunta solo con el panel abierto
                        Timer { running: ventana.modo === "media" && !!vMedia.p?.isPlaying; interval: 1000; repeat: true; onTriggered: vMedia.p.positionChanged() }
                    }
                    RowLayout {
                        spacing: 8
                        Boton { glifo: "󰒮"; enabled: !!vMedia.p?.canGoPrevious; onPulsado: vMedia.p.previous() }
                        Boton { glifo: vMedia.p?.isPlaying ? "󰏤" : "󰐊"; principal: true; onPulsado: vMedia.p.togglePlaying() }
                        Boton { glifo: "󰒭"; enabled: !!vMedia.p?.canGoNext; onPulsado: vMedia.p.next() }
                    }
                }
            }
        }

        // --- volumen y brillo ---
        Cara {
            id: vControles
            property int fila: -1 // la elegida con las flechas
            onVisibleAhoraChanged: if (visibleAhora) fila = -1
            readonly property var filas: [filaVolumen].concat(Array.from({ length: filasBrillo.count }, (_, i) => filasBrillo.itemAt(i)))
            function tecla(e) {
                const lado = { [Qt.Key_Left]: -1, [Qt.Key_Right]: 1 }[e.key], salto = { [Qt.Key_Up]: -1, [Qt.Key_Down]: 1 }[e.key];
                if (!lado && !salto) return;
                e.accepted = true;
                if (salto || fila < 0) fila = Math.max(0, Math.min(filas.length - 1, fila + (salto ?? 1)));
                if (lado) { const n = filas[fila]; n?.movido(Math.max(0, Math.min(1, n.valor + lado * (e.modifiers & Qt.ShiftModifier ? 0.1 : 0.01)))); }
            }
            implicitWidth: 440
            implicitHeight: columna.implicitHeight + 40
            Column {
                id: columna
                anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; leftMargin: 22; rightMargin: 22 }
                spacing: 16
                NivelVolumen { id: filaVolumen; width: parent.width; elegido: vControles.fila === 0 }
                Repeater {
                    id: filasBrillo
                    model: ventana.raiz.brillos
                    NivelBrillo {
                        required property int index
                        required property var model
                        width: columna.width
                        pantalla: model.pantalla; valor: model.valor
                        elegido: vControles.fila === index + 1
                    }
                }
            }
        }

        // --- lo que acaba de cambiar con las teclas ---
        Cara {
            id: vNivel
            property string cual: "volumen" // se queda mientras se desvanece
            readonly property string nuevo: ventana.raiz.nivel
            onNuevoChanged: if (nuevo) cual = nuevo
            implicitWidth: 380
            implicitHeight: 82
            NivelVolumen { visible: vNivel.cual === "volumen"; anchors { fill: parent; margins: 14; leftMargin: 20; rightMargin: 20 } }
            Repeater {
                model: ventana.raiz.brillos
                NivelBrillo {
                    required property var model
                    visible: vNivel.cual === model.pantalla
                    anchors { fill: parent; margins: 14; leftMargin: 20; rightMargin: 20 }
                    pantalla: model.pantalla; valor: model.valor
                }
            }
            HoverHandler { onHoveredChanged: ventana.raiz.sostener(hovered) } // para arrastrar sin prisa
        }

        // --- historial ---
        Cara {
            id: vHistorial
            implicitWidth: 460
            implicitHeight: Math.min(470, 74 + (ventana.raiz.historial.length ? Math.max(44, lista.contentHeight) : 92))
            RowLayout {
                id: cabecera
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14; leftMargin: 22 }
                Letra { Layout.fillWidth: true; text: "Notificaciones"; font { pixelSize: 17; weight: Font.Bold } }
                Boton { implicitWidth: 44; implicitHeight: 34; glifo: ventana.raiz.silencio ? "󰂛" : "󰂚"; principal: ventana.raiz.silencio; onPulsado: ventana.raiz.silencio = !ventana.raiz.silencio }
                Boton { implicitWidth: 44; implicitHeight: 34; glifo: "󰎟"; enabled: ventana.raiz.historial.length > 0; onPulsado: ventana.raiz.historial = [] }
            }
            Column {
                visible: ventana.raiz.historial.length === 0
                anchors { horizontalCenter: parent.horizontalCenter; top: cabecera.bottom; topMargin: 10 }
                spacing: 8
                Dibujo { nombre: "fantasma-dormido"; anchors.horizontalCenter: parent.horizontalCenter; sourceSize { width: 44; height: 44 } }
                Letra { text: "Nada por aquí"; color: ventana.raiz.tema.suave }
            }
            ListView {
                id: lista
                anchors { left: parent.left; right: parent.right; top: cabecera.bottom; bottom: parent.bottom; margins: 12; topMargin: 10; bottomMargin: 14 }
                clip: true
                spacing: 4
                model: vHistorial.visible ? ventana.raiz.historial : []
                delegate: Item {
                    id: fila
                    required property var modelData
                    width: lista.width
                    height: Math.max(52, textos.implicitHeight + 14)
                    RowLayout {
                        anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                        spacing: 12
                        Image { visible: fila.modelData.icono !== ""; source: fila.modelData.icono; sourceSize { width: 32; height: 32 } Layout.preferredWidth: 32; Layout.preferredHeight: 32; fillMode: Image.PreserveAspectFit }
                        ColumnLayout {
                            id: textos
                            spacing: 0
                            Letra { Layout.fillWidth: true; text: fila.modelData.titulo; font.pixelSize: 14 }
                            Letra { Layout.fillWidth: true; visible: text !== ""; text: fila.modelData.texto.replace(/<[^>]*>/g, "").replace(/\s+/g, " "); color: ventana.raiz.tema.suave; font.pixelSize: 13 }
                        }
                        Letra { text: Qt.formatTime(fila.modelData.hora, "HH:mm"); color: ventana.raiz.tema.suave; font.pixelSize: 12 }
                    }
                }
            }
        }
    }
}
