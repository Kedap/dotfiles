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
    readonly property string modo: raiz.aviso && aqui ? "aviso"
        : raiz.abierto && raiz.pantalla === screen.name ? raiz.abierto : "reloj"
    readonly property var cara: ({ reloj: vReloj, aviso: vAviso, media: vMedia, historial: vHistorial })[modo]
    readonly property bool critica: modo === "aviso" && raiz.aviso.urgency === 2

    anchors.top: true
    implicitWidth: 520
    implicitHeight: 500
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "isla"
    // Sobre una app a pantalla completa solo se ven las notificaciones
    WlrLayershell.layer: modo === "aviso" ? WlrLayer.Overlay : WlrLayer.Top
    WlrLayershell.keyboardFocus: modo === "media" || modo === "historial" ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    mask: Region { item: isla }

    HyprlandFocusGrab { // un clic fuera cierra el panel
        windows: [ventana]
        active: ventana.modo === "media" || ventana.modo === "historial"
        onCleared: ventana.raiz.abierto = ""
    }

    component Letra: Text {
        color: ventana.critica ? "#ffffff" : ventana.raiz.tema.texto
        font { family: "Google Sans Flex"; pixelSize: 15; weight: Font.Medium }
        elide: Text.ElideRight
        textFormat: Text.PlainText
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
        color: ventana.critica ? ventana.raiz.tema.error : ventana.raiz.tema.fondo
        clip: true
        focus: true
        Keys.onEscapePressed: ventana.raiz.abierto = ""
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
                    Image {
                        source: "file://" + Quickshell.env("HOME") + "/.cache/hypr-shell/iconos/musica.svg"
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
            function leer() {
                if (!nueva) return;
                n = nueva; titulo = n.summary; imagen = ventana.raiz.icono(n);
                texto = n.body.replace(/<[^>]*>/g, "").replace(/\s+/g, " ").trim();
                if (ventana.aqui) plazo.restart();
            }
            onNuevaChanged: leer()
            Component.onCompleted: leer()
            Connections { target: vAviso.nueva; function onSummaryChanged() { vAviso.leer(); } function onBodyChanged() { vAviso.leer(); } }

            implicitWidth: 440
            implicitHeight: Math.max(62, filaAviso.implicitHeight + 24)
            RowLayout {
                id: filaAviso
                anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; leftMargin: 18; rightMargin: 20 }
                spacing: 14
                ClippingRectangle {
                    visible: vAviso.imagen !== ""
                    implicitWidth: 38; implicitHeight: 38; radius: 11
                    color: "transparent"
                    Image { anchors.fill: parent; source: vAviso.imagen; fillMode: Image.PreserveAspectCrop; sourceSize { width: 76; height: 76 } }
                }
                ColumnLayout {
                    spacing: 1
                    Letra { Layout.fillWidth: true; text: vAviso.titulo; font.weight: Font.Bold }
                    Letra {
                        Layout.fillWidth: true
                        visible: text !== ""
                        text: vAviso.texto
                        color: ventana.critica ? "#ffffff" : ventana.raiz.tema.suave
                        font.pixelSize: 14; wrapMode: Text.Wrap; maximumLineCount: 3
                    }
                }
                Letra { visible: ventana.raiz.cola.length > 1; text: "+" + (ventana.raiz.cola.length - 1); color: ventana.raiz.tema.suave; font.pixelSize: 13 }
            }
            HoverHandler { id: encima }
            // Clic: la acción de la app, si tiene; si no, la descarta. Clic derecho: descartarla.
            TapHandler {
                onTapped: {
                    const n = ventana.raiz.aviso, a = n?.actions.find(x => x.identifier === "default");
                    if (a) a.invoke(); else n?.dismiss();
                    if (a && ventana.raiz.aviso === n) n.dismiss();
                }
            }
            TapHandler { acceptedButtons: Qt.RightButton; onTapped: ventana.raiz.aviso?.dismiss() }
        }
        Timer {
            id: plazo
            // Las críticas esperan un clic. Con el puntero encima no se va.
            interval: vAviso.n?.expireTimeout > 0 ? vAviso.n.expireTimeout : vAviso.n?.urgency === 0 ? 3000 : 6000
            onTriggered: {
                if (!ventana.raiz.aviso || ventana.critica) return;
                if (encima.hovered) restart(); else ventana.raiz.aviso.expire();
            }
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

        // --- historial ---
        Cara {
            id: vHistorial
            implicitWidth: 460
            implicitHeight: Math.min(470, 74 + Math.max(44, lista.contentHeight))
            RowLayout {
                id: cabecera
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14; leftMargin: 22 }
                Letra { Layout.fillWidth: true; text: "Notificaciones"; font { pixelSize: 17; weight: Font.Bold } }
                Boton { implicitWidth: 44; implicitHeight: 34; glifo: ventana.raiz.silencio ? "󰂛" : "󰂚"; principal: ventana.raiz.silencio; onPulsado: ventana.raiz.silencio = !ventana.raiz.silencio }
                Boton { implicitWidth: 44; implicitHeight: 34; glifo: "󰎟"; enabled: ventana.raiz.historial.length > 0; onPulsado: ventana.raiz.historial = [] }
            }
            Letra { visible: ventana.raiz.historial.length === 0; anchors { horizontalCenter: parent.horizontalCenter; top: cabecera.bottom; topMargin: 8 } text: "Nada por aquí"; color: ventana.raiz.tema.suave }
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
