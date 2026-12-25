/* La pieza «montecarlo»: qué parte de un cubo ocupa la bola que cabe dentro, en cualquier dimensión (capítulo «Calcular tirando dados»).

       :::pieza montecarlo

   Un deslizador, la dimensión. A la izquierda, las dos primeras coordenadas de los puntos (en azul, los que están en la bola); a la
   derecha, a qué distancia del centro cae cada uno. El botón echa más puntos y se compara la proporción con la exacta.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('montecarlo', function (div, p, L) {
        var pts = [], n = 0, dentro = 0, K = 44, h;
        var valores = L.controles(div, {dimension: {rango: {min: 2, max: 12, paso: 1, inicio: 2}}}, ['dimension'], function () { empezar(); });
        function volumen(d) { return d === 0 ? 1 : d === 1 ? 2 : 2 * Math.PI / d * volumen(d - 2); }
        function echar(k, u) {
            var d = valores.dimension;
            while (k-- > 0) {
                var s = 0, a = 0, b = 0;
                for (var j = 0; j < d; j++) { var x = 2 * u() - 1; s += x * x; if (j === 0) a = x; if (j === 1) b = x; }
                n++; if (s <= 1) dentro++;
                h[Math.min(K - 1, Math.floor(K * Math.sqrt(s) / Math.sqrt(12)))]++;
                pts.push([a, b, s <= 1]); if (pts.length > 1500) pts.shift();
            }
            mesa.dibujar();
        }
        function empezar() { pts = []; n = dentro = 0; h = new Array(K).fill(0); echar(1500, window.mesaDeAzar.fijo(5)); }
        var mesa = window.mesaDeAzar(div, {
            alto: function (ancho) { return ancho > 520 ? 280 : 480; },
            dibujar: function (g, ancho, alto, c) {
                var junto = ancho > 520, R = 118, cx = junto ? 134 : ancho / 2, cy = 130;
                g.strokeStyle = c.gris; g.lineWidth = 1; g.strokeRect(cx - R, cy - R, 2 * R, 2 * R);
                g.beginPath(); g.arc(cx, cy, R, 0, 7); g.stroke();
                [false, true].forEach(function (q) {
                    g.fillStyle = q ? c.acento : '#c3c9d1';
                    pts.forEach(function (t) { if (t[2] === q) { g.beginPath(); g.arc(cx + R * t[0], cy - R * t[1], q ? 2 : 1.3, 0, 7); g.fill(); } });
                });
                g.fillStyle = c.texto; g.fillText('las dos primeras coordenadas', cx, cy + R + 14);
                var x0 = junto ? 290 : 20, W = ancho - x0 - 16, base = junto ? 230 : 440, H = junto ? 200 : 150, m = Math.max.apply(null, h), max = Math.sqrt(12);
                h.forEach(function (k, j) { g.fillStyle = (j + 1) / K * max <= 1.01 ? c.acento : '#c3c9d1'; g.fillRect(x0 + W * j / K + 0.5, base - H * k / m, W / K - 1, H * k / m); });
                g.strokeStyle = c.gris; g.beginPath(); g.moveTo(x0, base); g.lineTo(x0 + W, base); g.stroke();
                g.fillStyle = c.texto; [0, 1, 2, 3].forEach(function (v) { g.fillText(v, x0 + W * v / max, base + 10); });
                g.strokeStyle = c.rojo; g.lineWidth = 1.5; g.beginPath(); g.moveTo(x0 + W / max, base); g.lineTo(x0 + W / max, base - H - 6); g.stroke();
                g.fillText('distancia al centro', x0 + W / 2, base + 26);
            },
            info: function () {
                var d = valores.dimension, e = volumen(d) / Math.pow(2, d);
                return 'Puntos: <b>' + n + '</b> · en la bola: <b>' + dentro + '</b>, un ' + L.formato(100 * dentro / n, 0.001) + ' %' +
                    '<br>Lo que ocupa la bola: <b>' + L.formato(100 * e, 0.001) + ' %</b> del cubo';
            },
            botones: [['Diez mil puntos más', function () { echar(10000, Math.random); }]]
        });
        empezar();
    });
})();
