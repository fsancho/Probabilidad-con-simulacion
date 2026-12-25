/* La pieza «campana»: la distribución EXACTA de la suma de n dados iguales, y la campana (capítulo «La campana aparece sola»).

       :::pieza campana

   Tres dados: el normal, uno que casi siempre da 1 y otro que solo da 1 o 6. Un deslizador, n. Sin azar: las probabilidades se
   calculan sumando un dado cada vez. El eje se ajusta a cada suma: se ve en desviaciones típicas.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('campana', function (div, p, L) {
        var DADOS = [
            {nombre: 'Un dado que casi siempre da 1', p: [0.7, 0.1, 0, 0.1, 0, 0.1]},
            {nombre: 'Un dado que solo da 1 o 6', p: [0.5, 0, 0, 0, 0, 0.5]},
            {nombre: 'Un dado normal', p: [1 / 6, 1 / 6, 1 / 6, 1 / 6, 1 / 6, 1 / 6]}
        ];
        var cual = 0, memoria = {};
        var valores = L.controles(div, {n: {rango: {min: 1, max: 80, paso: 1, inicio: 3}}}, ['n'], function () { mesa.dibujar(); });
        function suma(n) {                                // [probabilidades de n, n+1, …, 6n]
            var m = memoria[cual] = memoria[cual] || [[1]];
            while (m.length <= n) {
                var a = m[m.length - 1], b = new Array(a.length + 5).fill(0);
                a.forEach(function (x, i) { DADOS[cual].p.forEach(function (q, j) { b[i + j] += x * q; }); });
                m.push(b);
            }
            return m[n];
        }
        var mesa = window.mesaDeAzar(div, {
            alto: function (ancho) { return Math.max(200, ancho * 0.36); },
            dibujar: function (g, ancho, alto, c) {
                var n = valores.n, d = DADOS[cual].p, q = suma(n), base = alto - 22;
                var mu = d.reduce(function (s, x, i) { return s + x * (i + 1); }, 0), va = d.reduce(function (s, x, i) { return s + x * (i + 1 - mu) * (i + 1 - mu); }, 0);
                var s = Math.sqrt(n * va), X = function (z) { return ancho / 2 + z * (ancho - 40) / 8; };
                // (el salto entre valores posibles: 5 con el dado de 1 o 6)
                var salto = cual === 1 ? 5 : 1, max = 0.45;
                q.forEach(function (x) { max = Math.max(max, Math.min(1.1, x * s / salto)); });
                var Y = function (f) { return base - (base - 10) * f / max; };
                g.fillStyle = c.acento; g.globalAlpha = 0.6;
                q.forEach(function (x, i) {
                    var z = (i + n - n * mu) / s, w = salto / s;
                    if (x > 1e-9 && Math.abs(z) < 4.2) { var a = X(z - w / 2), b = X(z + w / 2), y = Y(Math.min(max, x * s / salto)); g.fillRect(a, y, Math.max(1, b - a - (b - a > 4 ? 1 : 0)), base - y); }
                });
                g.globalAlpha = 1; g.strokeStyle = c.rojo; g.lineWidth = 2.2; g.beginPath();
                for (var z = -4; z <= 4.001; z += 0.05) { g[z === -4 ? 'moveTo' : 'lineTo'](X(z), Y(Math.exp(-z * z / 2) / Math.sqrt(2 * Math.PI))); }
                g.stroke();
                g.strokeStyle = '#999'; g.lineWidth = 1; g.beginPath(); g.moveTo(X(-4), base); g.lineTo(X(4), base); g.stroke();
                g.fillStyle = c.texto;
                for (var k = -3; k <= 3; k++) { g.beginPath(); g.moveTo(X(k), base); g.lineTo(X(k), base + 4); g.stroke(); g.fillText(L.formato(n * mu + k * s, 0.1), X(k), base + 13); }
            },
            info: function () {
                var d = DADOS[cual].p.map(function (x, i) { return x > 0 ? (i + 1) + ': ' + L.formato(100 * x, 1) + ' %' : ''; }).filter(Boolean).join(' · ');
                return DADOS[cual].nombre + ' (' + d + ')<br>En barras, la suma de <b>' + valores.n + '</b>; en rojo, la campana con su misma media y su misma desviación típica';
            },
            botones: [['Cambiar de dado', function () { cual = (cual + 1) % 3; }]]
        });
        mesa.dibujar();
    });
})();
