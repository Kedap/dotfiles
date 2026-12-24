// Colores del fondo (Material You); bin/fondo.sh reescribe el archivo y se aplican solos.
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: tema
    property string nombre: "esquema"
    readonly property FileView archivo: FileView {
        path: Quickshell.env("HOME") + "/.cache/hypr-shell/" + tema.nombre + ".json"
        watchChanges: true
        blockLoading: true
        onFileChanged: reload()
    }
    readonly property var colores: {
        try { return JSON.parse(archivo.text()).colours; } catch (e) { return {}; }
    }
    function de(nombre: string, respaldo: string): color { return "#" + (colores[nombre] ?? respaldo); }

    readonly property color superficie: de("surface", "111416")
    readonly property color fondo: de("surfaceContainer", "1d2022")
    readonly property color alto: de("surfaceContainerHighest", "323537")
    readonly property color texto: de("onSurface", "e1e2e5")
    readonly property color suave: de("onSurfaceVariant", "c1c7ce")
    readonly property color acento: de("primary", "8fcff3")
    readonly property color sobreAcento: de("onPrimary", "003549")
    readonly property color terciario: de("tertiary", "cdc0e9")
    readonly property color lila: de("lila", "c4b5fd")
    readonly property color cielo: de("cielo", "7fd0ff")
    readonly property color mantequilla: "#ffe066" // el de Pac-Man: no cambia con el fondo
    readonly property color error: de("errorContainer", "93000a")
}
