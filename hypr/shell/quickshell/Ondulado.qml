// Rectángulo redondeado con el borde en ondas, como las formas de Material 3.
// Con "onda" en 0 es uno normal; las crestas van hacia dentro y nunca se sale de su tamaño.
import QtQuick
import QtQuick.Shapes

Item {
    id: forma
    property color color
    property real radio: Math.min(width, height) * 0.36
    property real onda: 3      // alto de cada cresta
    property int crestas: 12

    function borde(): list<point> {
        const a = onda / 2, w = width - onda, h = height - onda; // el centro de la onda va por dentro
        if (w <= 0 || h <= 0) return [];
        const r = Math.max(0.1, Math.min(radio, w / 2, h / 2)), arco = Math.PI * r / 2, largo = 2 * (w + h - 4 * r) + 4 * arco;
        // Cada lado y la esquina que le sigue: dónde empieza, hacia dónde va
        const lados = [[r, 0, 1, 0, w - 2 * r], [w, r, 0, 1, h - 2 * r], [w - r, h, -1, 0, w - 2 * r], [0, h - r, 0, -1, h - 2 * r]];
        const n = Math.ceil(largo / 1.5), puntos = [];
        for (let i = 0; i <= n; i++) {
            const s = largo * (i % n) / n;
            let q = s, k = 0;
            while (k < 3 && q > lados[k][4] + arco) q -= lados[k++][4] + arco;
            const [x0, y0, dx, dy, recto] = lados[k];
            let x = x0 + dx * Math.min(q, recto), y = y0 + dy * Math.min(q, recto), nx = dy, ny = -dx; // normal hacia fuera
            if (q > recto) {
                const t = (q - recto) / r, cx = x - nx * r, cy = y - ny * r;
                [nx, ny] = [nx * Math.cos(t) + dx * Math.sin(t), ny * Math.cos(t) + dy * Math.sin(t)];
                x = cx + nx * r; y = cy + ny * r;
            }
            const alto = a * Math.cos(2 * Math.PI * crestas * s / largo);
            puntos.push(Qt.point(x + a + nx * alto, y + a + ny * alto));
        }
        return puntos;
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: forma.color; strokeColor: "transparent"; strokeWidth: 0
            PathPolyline { path: forma.borde() }
        }
    }
}
