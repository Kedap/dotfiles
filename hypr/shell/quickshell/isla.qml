//@ pragma IconTheme Tela-dark
// Isla del lab: reloj y canción que se transforman en notificación, panel
// multimedia o historial. Es también el servidor de notificaciones.
// Órdenes: quickshell -p hypr/shell/quickshell/isla.qml ipc call isla borrar|historial|media|silencio
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Notifications

ShellRoot {
    id: estado

    property var cola: []          // notificaciones por mostrar; la primera está en pantalla
    readonly property var aviso: cola[0] ?? null
    property var historial: []     // copias: la original se cierra al salir de pantalla
    property int recibidas: 0      // en toda la sesión; el bloqueo cuenta las nuevas
    property bool silencio: false
    property string abierto: ""    // "", "media" o "historial"
    property string pantalla: ""   // monitor donde se abrió
    readonly property string enfocada: Hyprland.focusedMonitor?.name ?? ""

    readonly property var reproductor: {
        const con = Mpris.players.values.filter(p => p.trackTitle);
        return con.find(p => p.isPlaying) ?? con[0] ?? null;
    }

    function abrir(que: string, donde: string): void {
        const igual = abierto === que && pantalla === donde;
        pantalla = donde;
        abierto = igual ? "" : que;
    }
    function quitar(n): void { cola = cola.filter(x => x !== n); }
    function icono(n): string {
        const i = n.image || n.appIcon;
        if (!i) return "";
        if (i.startsWith("/")) return "file://" + i;
        return i.includes("://") ? i : Quickshell.iconPath(i, true);
    }

    NotificationServer {
        actionsSupported: true
        imageSupported: true
        onNotification: n => {
            n.tracked = true;
            estado.recibidas++;
            const i = estado.icono(n);
            estado.historial = [{
                titulo: n.summary, texto: n.body, app: n.appName, hora: new Date(),
                icono: i.startsWith("image://qsimage") ? "" : i // esa imagen se borra con la original
            }, ...estado.historial].slice(0, 50);
            if (estado.silencio && n.urgency !== NotificationUrgency.Critical) { n.expire(); return; }
            n.closed.connect(() => estado.quitar(n));
            estado.cola = [...estado.cola, n];
        }
    }

    IpcHandler {
        target: "isla"
        function borrar(): void { estado.historial = []; for (const n of [...estado.cola]) n.dismiss(); }
        function recibidas(): int { return estado.recibidas; }
        function historial(): void { estado.abrir("historial", estado.enfocada); }
        function media(): void { estado.abrir("media", estado.enfocada); }
        function silencio(): bool { return estado.silencio = !estado.silencio; }
    }

    readonly property Colores tema: Colores {}

    SystemClock { id: reloj; precision: SystemClock.Minutes }
    readonly property date ahora: reloj.date

    Variants {
        model: Quickshell.screens
        VentanaIsla {
            required property var modelData
            screen: modelData
            raiz: estado
        }
    }
}
