// El avance de una canción: lo que ya sonó ondula, como en Material 3, con una baya en
// la punta. En pausa la onda se aplana.
import QtQuick
import QtQuick.Shapes

Item {
    id: onda
    property real valor: 0      // de 0 a 1
    property bool viva: false
    property bool movible: false
    property color tono
    property color resto
    signal buscado(real v)      // al soltar, no mientras se arrastra

    readonly property real visto: zona.pressed ? zona.destino : valor
    readonly property real recorrido: width - cabeza.width
    readonly property real ciclo: 34
    property real alto: viva && !zona.pressed ? 4 : 0
    Behavior on alto { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }
    property real fase: 0
    NumberAnimation on fase { from: 0; to: 1; duration: 1500; loops: Animation.Infinite; running: onda.visible; paused: running && !onda.viva }
    implicitHeight: 28

    // La curva se calcula una vez y se desliza un ciclo: moverla no cuesta volver a dibujarla
    Item {
        width: cabeza.x + cabeza.width / 2; height: parent.height
        clip: true
        Shape {
            x: (onda.fase - 1) * onda.ciclo
            width: onda.width + onda.ciclo; height: parent.height
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: onda.tono; strokeWidth: 5; fillColor: "transparent"
                capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
                PathPolyline {
                    path: Array.from({ length: Math.ceil((onda.width + onda.ciclo) / 2) + 1 },
                        (_, i) => Qt.point(i * 2, onda.height / 2 + onda.alto * Math.sin(2 * Math.PI * i * 2 / onda.ciclo)))
                }
            }
        }
    }
    Rectangle { // lo que falta
        x: cabeza.x + cabeza.width + 5
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(0, onda.width - x); height: 4; radius: 2
        color: onda.resto
    }
    Rectangle { // la baya
        id: cabeza
        width: 14; height: 14; radius: 7
        x: onda.recorrido * onda.visto
        y: (parent.height - height) / 2 + onda.alto * Math.sin(2 * Math.PI * (x + width / 2 - (onda.fase - 1) * onda.ciclo) / onda.ciclo)
        color: "#fff0cc" // el de iconos/bolita.svg
        scale: zona.pressed ? 1.3 : zona.containsMouse && onda.movible ? 1.15 : 1
        Behavior on scale { NumberAnimation { duration: 120 } }
    }
    MouseArea {
        id: zona
        property real destino: 0
        anchors.fill: parent
        enabled: onda.movible
        hoverEnabled: true
        cursorShape: onda.movible ? Qt.PointingHandCursor : Qt.ArrowCursor
        preventStealing: true
        function llevar(x) { destino = Math.max(0, Math.min(1, (x - cabeza.width / 2) / onda.recorrido)); }
        onPressed: e => llevar(e.x)
        onPositionChanged: e => { if (pressed) llevar(e.x); }
        onReleased: onda.buscado(destino)
    }
}
