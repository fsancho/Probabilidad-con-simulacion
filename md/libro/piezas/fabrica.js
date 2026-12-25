/* La pieza «fabrica»: la transformada inversa (capítulo «Fabricar azar»).

       :::pieza fabrica

   Un número al azar entre 0 y 1 se pone en el eje vertical, se va en horizontal hasta la curva (la función de distribución) y se baja.
   Debajo se acumulan los valores fabricados, con la densidad que se buscaba. Un botón cambia de distribución.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('fabrica', function (div, p, L) {
        // nombre, máximo del eje, F, inversa y densidad
        var D = [
            ['una espera', 6, function (x) { return 1 - Math.exp(-x); }, function (u) { return -Math.log(1 - u); }, function (x) { return Math.exp(-x); }],
            ['parecida a la campana', 6, function (x) { return 1 / (1 + Math.exp(-(x - 3) / 0.45)); }, function (u) { return 3 + 0.45 * Math.log(u / (1 - u)); },
                function (x) { var e = Math.exp(-(x - 3) / 0.45); return e / (0.45 * (1 + e) * (1 + e)); }],
            ['dos montones', 6, function (x) { return x < 1 ? 0 : x < 2 ? 0.7 * (x - 1) : x < 4 ? 0.7 : x < 5 ? 0.7 + 0.3 * (x - 4) : 1; },
                function (u) { return u < 0.7 ? 1 + u / 0.7 : 4 + (u - 0.7) / 0.3; }, function (x) { return x > 1 && x < 2 ? 0.7 : x > 4 && x < 5 ? 0.3 : 0; }]
        ], cual = 0, K = 36, cuentas, n, u, x;
        function borrar() { cuentas = new Array(K).fill(0); n = 0; }
        function uno(azar) { u = azar(); x = D[cual][3](u); n++; var i = Math.floor(K * x / D[cual][1]); if (i >= 0 && i < K) cuentas[i]++; }
        function varios(k, azar) { while (k-- > 0) uno(azar || Math.random); mesa.dibujar(); }
        var mesa = window.mesaDeAzar(div, {
            alto: function () { return 360; },
            dibujar: function (g, ancho, alto, c) {
                var d = D[cual], x0 = 50, W = Math.min(560, ancho - x0 - 16), H = 180, y0 = 12, X = function (v) { return x0 + W * v / d[1]; }, Y = function (v) { return y0 + H * (1 - v); }, i, v;
                g.strokeStyle = '#c4c9d0'; g.lineWidth = 1; g.strokeRect(x0, y0, W, H);
                g.fillStyle = c.texto; g.textAlign = 'right'; g.fillText('1', x0 - 8, Y(1)); g.fillText('0', x0 - 8, Y(0));
                g.strokeStyle = c.acento; g.lineWidth = 2; g.beginPath();
                for (i = 0; i <= 300; i++) { v = d[1] * i / 300; if (i) g.lineTo(X(v), Y(d[2](v))); else g.moveTo(X(v), Y(d[2](v))); }
                g.stroke();
                if (x <= d[1]) {
                    g.strokeStyle = g.fillStyle = c.rojo; g.lineWidth = 1.5; g.beginPath(); g.moveTo(x0, Y(u)); g.lineTo(X(x), Y(u)); g.lineTo(X(x), y0 + H + 14); g.stroke();
                    g.beginPath(); g.arc(x0, Y(u), 4, 0, 7); g.fill(); g.beginPath(); g.arc(X(x), y0 + H + 14, 4, 0, 7); g.fill();
                    g.fillText(L.formato(u, 0.01), x0 - 8, Y(u));
                }
                var base = alto - 8, h = 128, tope = 1.05, a = d[1] / K;
                g.fillStyle = '#b9c6d6';
                cuentas.forEach(function (k, j) { var b = Math.min(h, h * k / n / a / tope); g.fillRect(X(j * a) + 0.5, base - b, W / K - 1, b); });
                g.strokeStyle = c.acento; g.lineWidth = 1.5; g.beginPath();
                for (i = 0; i <= 300; i++) { v = d[1] * i / 300; if (i) g.lineTo(X(v), base - h * d[4](v) / tope); else g.moveTo(X(v), base - h * d[4](v) / tope); }
                g.stroke(); g.textAlign = 'center';
            },
            info: function () { return 'Se fabrica <b>' + D[cual][0] + '</b>. Valores: <b>' + n + '</b>. El último: ' + L.formato(u, 0.01) + ' → <b>' + L.formato(x, 0.01) + '</b>'; },
            botones: [['Uno', function () { varios(1); }], ['Mil', function () { varios(1000); }], ['Otra distribución', function () { cual = (cual + 1) % D.length; borrar(); varios(200); }]]
        });
        borrar(); varios(200, window.mesaDeAzar.fijo(2));
    });
})();
