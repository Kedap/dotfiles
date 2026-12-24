//@ pragma IconTheme Tela-dark
// Isla del lab: reloj y canción que se transforman en notificación, panel
// multimedia, historial o volumen y brillo. Es también el servidor de notificaciones.
// Órdenes: quickshell -p hypr/shell/quickshell/isla.qml ipc call isla borrar|historial|media|controles|silencio
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Notifications
import Quickshell.Services.Pipewire

ShellRoot {
    id: estado

    property var cola: []          // notificaciones por mostrar; la primera está en pantalla
    readonly property var aviso: cola[0] ?? null
    property var historial: []     // copias: la original se cierra al salir de pantalla
    property int recibidas: 0      // en toda la sesión; el bloqueo cuenta las nuevas
    property bool silencio: false
    property string abierto: ""    // "", "media", "historial" o "controles"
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
        if (abierto === "controles") lector.running = true;
    }

    // --- volumen y brillo ---
    readonly property var salida: Pipewire.defaultAudioSink
    readonly property var audio: salida?.audio ?? null
    property string nivel: ""      // lo que acaba de cambiar: "volumen" o la pantalla del brillo
    property ListModel brillos: ListModel {} // pantalla, valor (0 a 1): solo las que se dejan cambiar
    property var porPoner: ({})    // pantalla → último valor pedido
    readonly property string guion: Quickshell.shellPath("../bin/brillo.sh")

    function mostrarNivel(cual: string): void { nivel = cual; if (!sostenido) seVa.restart(); }
    property bool sostenido: false // con el puntero encima no se va
    function sostener(si: bool): void { sostenido = si; if (si) seVa.stop(); else if (nivel) seVa.restart(); }
    function ponerVolumen(v: real): void {
        if (!audio) return;
        audio.muted = false;
        audio.volume = Math.max(0, Math.min(1, v));
    }
    function anotarBrillo(pantalla: string, v: real): void {
        for (let i = 0; i < brillos.count; i++)
            if (brillos.get(i).pantalla === pantalla) { brillos.setProperty(i, "valor", v); return; }
        brillos.append({ pantalla: pantalla, valor: v });
    }
    function ponerBrillo(pantalla: string, v: real): void {
        v = Math.max(0, Math.min(1, v));
        anotarBrillo(pantalla, v);
        porPoner[pantalla] = Math.round(v * 100);
        mandarBrillo();
    }
    // Uno a la vez y siempre el último: un monitor tarda más en responder que el puntero en moverse
    function mandarBrillo(): void {
        const pantalla = Object.keys(porPoner)[0];
        if (!pantalla || escritor.running) return;
        escritor.command = [guion, "poner", pantalla, String(porPoner[pantalla])];
        delete porPoner[pantalla];
        escritor.running = true;
    }
    Process { id: escritor; onExited: estado.mandarBrillo() }
    Process {
        id: lector
        command: [estado.guion, "listar"]
        stdout: StdioCollector {
            onStreamFinished: {
                const filas = text.trim().split("\n").filter(x => x).map(x => x.split(" "));
                for (let i = estado.brillos.count - 1; i >= 0; i--)
                    if (!filas.some(f => f[0] === estado.brillos.get(i).pantalla)) estado.brillos.remove(i);
                for (const [p, n] of filas) if (!(p in estado.porPoner)) estado.anotarBrillo(p, n / 100);
            }
        }
    }
    Timer { id: seVa; interval: 1500; onTriggered: estado.nivel = "" }
    PwObjectTracker { objects: [estado.salida] }
    // Al arrancar o cambiar de salida el volumen llega solo: eso no se enseña
    onSalidaChanged: asentar.restart()
    Timer { id: asentar; interval: 1000; running: true }
    Connections {
        target: estado.audio
        function avisar() { if (!asentar.running && estado.abierto !== "controles") estado.mostrarNivel("volumen"); }
        function onVolumeChanged() { avisar(); }
        function onMutedChanged() { avisar(); }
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
            if (!n.transient) estado.historial = [{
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
        function controles(): void { estado.abrir("controles", estado.enfocada); }
        function brillo(pantalla: string, valor: int): void {
            estado.anotarBrillo(pantalla, valor / 100);
            if (estado.abierto !== "controles") estado.mostrarNivel(pantalla);
        }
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
