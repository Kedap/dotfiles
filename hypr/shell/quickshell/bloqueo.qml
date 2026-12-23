//@ pragma ShellId hypr-bloqueo
// Bloqueo del lab. Lo abre bin/bloquear.sh y termina al desbloquear. Si se cae,
// Hyprland deja la pantalla cerrada y bloquear.sh pone hyprlock.
import QtQuick
import QtQuick.Effects
import M3Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Wayland

ShellRoot {
    id: estado

    property string clave: ""
    property string aviso: ""
    property bool fallo: false
    property bool saliendo: false
    property bool mayusculas: false
    property string distribucion: ""
    readonly property bool comprobando: pam.active
    readonly property Colores tema: Colores {}
    // Polígonos de Material 3 y corazones, en otro orden en cada bloqueo
    readonly property var formas: [
        MaterialShape.Heart, MaterialShape.Cookie4Sided, MaterialShape.Sunny, MaterialShape.Pentagon, MaterialShape.Gem,
        MaterialShape.SoftBurst, MaterialShape.Diamond, MaterialShape.VerySunny, MaterialShape.Ghostish, MaterialShape.ClamShell,
        MaterialShape.Slanted, MaterialShape.Arch, MaterialShape.Triangle, MaterialShape.Flower
    ].map(f => [Math.random(), f]).sort((a, b) => a[0] - b[0]).map(x => x[1])

    function tecla(e): void {
        if (comprobando || saliendo) return;
        const ctrl = e.modifiers & Qt.ControlModifier;
        if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
            if (clave) { aviso = ""; pam.start(); }
        } else if (e.key === Qt.Key_Escape || (ctrl && (e.key === Qt.Key_U || e.key === Qt.Key_Backspace))) clave = "";
        else if (e.key === Qt.Key_Backspace) clave = [...clave].slice(0, -1).join("");
        else if (!ctrl && /^[^\x00-\x1f\x7f-\x9f]+$/.test(e.text)) { clave += e.text; fallo = false; aviso = ""; }
    }

    // No recargar a medias si el archivo cambia con la pantalla bloqueada
    Component.onCompleted: Quickshell.watchFiles = false

    PamContext {
        id: pam
        config: "hyprlock" // el mismo de hyprlock, en /etc/pam.d
        onPamMessage: if (!responseRequired && message) estado.aviso = message
        onResponseRequiredChanged: if (responseRequired) { respond(estado.clave); estado.clave = ""; }
        onCompleted: r => {
            estado.clave = "";
            if (r === PamResult.Success) { estado.saliendo = true; salida.start(); return; }
            estado.fallo = true;
            if (!estado.aviso) estado.aviso = r === PamResult.MaxTries ? "Demasiados intentos" : "Contraseña incorrecta";
        }
        onError: e => { estado.clave = ""; estado.fallo = true; estado.aviso = "No se pudo comprobar la contraseña"; }
    }
    Timer { id: salida; interval: 260; onTriggered: { sesion.locked = false; Qt.exit(42); } } // bloquear.sh espera este código

    // Bloq Mayús y distribución: con Dvorak y latam a la vez, saber cuál escribe evita errores
    Process {
        id: teclado
        command: ["sh", "-c", "hyprctl devices -j | jq -r '(any(.keyboards[]; .capsLock)), (.keyboards[] | select(.main) | .active_keymap)'"]
        stdout: StdioCollector {
            onStreamFinished: { const [m, d] = text.trim().split("\n"); estado.mayusculas = m === "true"; estado.distribucion = d ?? ""; }
        }
    }
    Timer { interval: 700; running: true; repeat: true; triggeredOnStart: true; onTriggered: teclado.running = true }
    SystemClock { id: reloj; precision: SystemClock.Minutes }

    WlSessionLock {
        id: sesion
        locked: true

        WlSessionLockSurface {
            id: superficie
            color: estado.tema.superficie

            component Letra: Text {
                anchors.horizontalCenter: parent.horizontalCenter
                color: estado.tema.texto
                font { family: "Google Sans Flex"; pixelSize: 18; weight: Font.Medium }
                textFormat: Text.PlainText
            }

            Image {
                id: foto
                anchors.fill: parent
                source: "file://" + Quickshell.env("HOME") + "/.cache/hypr-shell/fondo"
                sourceSize { width: 960; height: 540 } // se desenfoca: no hace falta más
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                visible: false
            }
            MultiEffect {
                anchors.fill: parent
                source: foto
                blurEnabled: true; blur: 1; blurMax: 48
                autoPaddingEnabled: false
                opacity: foto.status === Image.Ready ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 400 } }
            }
            Rectangle { anchors.fill: parent; color: estado.tema.superficie; opacity: 0.45 }

            Item {
                id: todo
                anchors.fill: parent
                focus: true
                Keys.onPressed: e => estado.tecla(e)
                property bool listo: false
                Component.onCompleted: { listo = true; forceActiveFocus(); }
                opacity: listo && !estado.saliendo ? 1 : 0
                scale: !listo ? 0.95 : estado.saliendo ? 1.05 : 1
                Behavior on opacity { NumberAnimation { duration: 240 } }
                Behavior on scale { NumberAnimation { duration: 500; easing.type: Easing.OutCubic } }
                MouseArea { anchors.fill: parent; cursorShape: Qt.BlankCursor; onClicked: todo.forceActiveFocus() }

                Column {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: -30
                    Letra { text: Qt.formatTime(reloj.date, "HH:mm"); font.pixelSize: 128 }
                    Letra { text: reloj.date.toLocaleDateString(Qt.locale(), "dddd d 'de' MMMM"); color: estado.tema.suave; font.pixelSize: 23 }
                    Item { width: 1; height: 44 }
                    Image { // sin ~/.face no ocupa sitio
                        anchors.horizontalCenter: parent.horizontalCenter
                        source: "file://" + Quickshell.env("HOME") + "/.cache/hypr-shell/avatar.png"
                        visible: status === Image.Ready
                        sourceSize { width: 180; height: 180 }
                    }
                    Item { width: 1; height: 34 }

                    Rectangle {
                        id: campo
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Math.max(estado.clave ? 300 : 230, Math.min(460, letras.width + 56))
                        height: 60
                        radius: 30
                        color: estado.fallo ? estado.tema.error : estado.tema.fondo
                        transform: Translate { id: sacudida }
                        Behavior on width { NumberAnimation { duration: 350; easing.type: Easing.OutCubic } }
                        Behavior on color { ColorAnimation { duration: 200 } }
                        SequentialAnimation {
                            running: estado.fallo
                            NumberAnimation { target: sacudida; property: "x"; to: -14; duration: 60 }
                            NumberAnimation { target: sacudida; property: "x"; to: 12; duration: 80 }
                            NumberAnimation { target: sacudida; property: "x"; to: -7; duration: 80 }
                            NumberAnimation { target: sacudida; property: "x"; to: 0; duration: 90 }
                        }

                        Row {
                            anchors.centerIn: parent
                            spacing: 10
                            opacity: estado.clave ? 0 : 1
                            Behavior on opacity { NumberAnimation { duration: 150 } }
                            Text { text: estado.comprobando ? "󰔟" : "󰌾"; color: pista.color; anchors.verticalCenter: parent.verticalCenter; font { family: "CaskaydiaCove Nerd Font Propo"; pixelSize: 18 } }
                            Text { id: pista; text: estado.comprobando ? "Comprobando…" : "Contraseña"; color: estado.fallo ? "#ffffff" : estado.tema.suave; font { family: "Google Sans Flex"; pixelSize: 17; weight: Font.Medium } }
                        }

                        Item {
                            anchors { fill: parent; leftMargin: 22; rightMargin: 22 }
                            clip: true
                            ListView {
                                id: letras
                                readonly property real paso: 30
                                width: count * paso
                                height: parent.height
                                // Centradas; si no caben, se ve el final
                                x: width > parent.width ? parent.width - width : (parent.width - width) / 2
                                Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                                orientation: ListView.Horizontal
                                interactive: false
                                // Solo la cantidad: la contraseña no pasa por el modelo
                                model: ScriptModel { values: Array.from([...estado.clave].keys()) }
                                delegate: Item {
                                    id: letra
                                    required property int index
                                    width: letras.paso
                                    height: letras.height
                                    MaterialShape {
                                        id: forma
                                        anchors.centerIn: parent
                                        implicitSize: 24
                                        color: estado.tema.texto
                                        // Fija al nacer: al borrar, index vale -1 y cada aviso en el
                                        // registro delataría cuántas letras tiene la contraseña
                                        Component.onCompleted: shape = estado.formas[letra.index % estado.formas.length]
                                    }
                                    ParallelAnimation {
                                        running: true
                                        NumberAnimation { target: forma; property: "opacity"; from: 0; to: 1; duration: 120 }
                                        NumberAnimation { target: forma; property: "rotation"; from: -100; to: 0; duration: 420; easing.type: Easing.OutCubic }
                                        SequentialAnimation {
                                            NumberAnimation { target: forma; property: "scale"; from: 0; to: 1.45; duration: 170; easing.type: Easing.OutCubic }
                                            NumberAnimation { target: forma; property: "scale"; to: 1; duration: 300; easing { type: Easing.OutBack; overshoot: 2.5 } }
                                        }
                                    }
                                    ListView.onRemove: borrar.start()
                                    SequentialAnimation {
                                        id: borrar
                                        PropertyAction { target: letra; property: "ListView.delayRemove"; value: true }
                                        ParallelAnimation {
                                            NumberAnimation { target: forma; property: "opacity"; to: 0; duration: 150 }
                                            NumberAnimation { target: forma; property: "scale"; to: 0.3; duration: 150 }
                                        }
                                        PropertyAction { target: letra; property: "ListView.delayRemove"; value: false }
                                    }
                                }
                            }
                        }
                    }
                    Item { width: 1; height: 16 }
                    Letra {
                        text: estado.aviso || (estado.mayusculas ? "Bloq Mayús está activado" : " ")
                        color: estado.tema.terciario
                        font.pixelSize: 16
                    }
                }
                Letra { anchors { bottom: parent.bottom; bottomMargin: 26 } text: estado.distribucion; color: estado.tema.suave; font.pixelSize: 14 }
            }
        }
    }
}
