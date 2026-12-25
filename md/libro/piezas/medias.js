/* La pieza «medias»: doce series de medias acumuladas, que se asientan o no (capítulo «Por qué funciona simular»).

       :::pieza medias

   Tres azares: una moneda (+1 o −1), un dado (centrado: menos 3.5) y el faro (Cauchy, que no tiene media). El eje horizontal es logarítmico. En rojo, las
   series que ahora mismo están fuera de la banda. Empieza con 100 repeticiones, siempre las mismas (es lo que se imprime).  */
(function () {
    'use strict';
    window.libroPiezas.registrar('medias', function (div, p, L) {
        var AZAR = [
            {nombre: 'Moneda: +1 o −1', f: function (u) { return u() < 0.5 ? 1 : -1; }},
            {nombre: 'Dado, menos 3,5', f: function (u) { return Math.floor(6 * u()) - 2.5; }},
            {nombre: 'El faro', f: function (u) { return Math.tan(Math.PI * (u() - 0.5)); }}
        ];
        var cual = 0, SERIES = 12, BANDA = 0.1, n, sumas, puntos, MAX = 1e5;
        function empezar(azar) {
            n = 0; sumas = []; puntos = [];
            for (var i = 0; i < SERIES; i++) { sumas.push(0); puntos.push([]); }
            avanzar(100, azar);
        }
        function avanzar(hasta, azar) {
            hasta = Math.min(hasta, MAX);
            while (n < hasta) {
                n++;
                var anota = n < 100 || n === hasta || Math.floor(60 * Math.log10(n)) !== Math.floor(60 * Math.log10(n - 1));
                for (var i = 0; i < SERIES; i++) {
                    sumas[i] += AZAR[cual].f(azar);
                    if (anota) { puntos[i].push([n, sumas[i] / n]); }
                }
            }
        }
        function fuera() { return sumas.filter(function (s) { return Math.abs(s / n) > BANDA; }).length; }
        var mesa = window.mesaDeAzar(div, {
            alto: function () { return 240; },
            dibujar: function (g, ancho, alto, c) {
                var M = 34, base = alto - 22, topes = 1.2, xmax = Math.max(1000, n);
                var X = function (k) { return M + (ancho - M - 10) * Math.log(k) / Math.log(xmax); }, Y = function (v) { return 8 + (base - 8) * (topes - v) / (2 * topes); };
                g.fillStyle = '#eef3f8'; g.fillRect(M, Y(BANDA), ancho - M - 10, Y(-BANDA) - Y(BANDA));
                g.strokeStyle = '#888'; g.beginPath(); g.moveTo(M, Y(0)); g.lineTo(ancho - 10, Y(0)); g.stroke();
                g.fillStyle = c.texto;
                [-1, -0.5, 0, 0.5, 1].forEach(function (v) { g.fillText(L.formato(v, 0.1), 16, Y(v)); });
                for (var k = 1; k <= xmax; k *= 10) { g.beginPath(); g.moveTo(X(k), base); g.lineTo(X(k), base + 4); g.stroke(); g.fillText(String(k).replace(/000$/, '\u00a0000'), Math.min(X(k), ancho - 24), base + 13); }
                g.save(); g.beginPath(); g.rect(M, 4, ancho - M - 10, base - 4); g.clip();
                puntos.forEach(function (s, i) {
                    g.strokeStyle = Math.abs(sumas[i] / n) > BANDA ? c.rojo : c.acento; g.globalAlpha = 0.65; g.lineWidth = 1.3;
                    g.beginPath(); s.forEach(function (q, k) { g[k ? 'lineTo' : 'moveTo'](X(q[0]), Y(q[1])); }); g.stroke();
                });
                g.restore();
            },
            info: function () {
                return AZAR[cual].nombre + '. Doce series de <b>' + String(n).replace(/(\d)(\d{3})$/, '$1\u00a0$2') + '</b> repeticiones.<br>Con la media a más de 0,1 del centro: <b>' + fuera() + '</b> de 12';
            },
            botones: [
                ['Diez veces más', function () { avanzar(n * 10, Math.random); }],
                ['Empezar otra vez', function () { empezar(Math.random); }],
                ['Cambiar de azar', function () { cual = (cual + 1) % 3; empezar(Math.random); }]
            ]
        });
        empezar(window.mesaDeAzar.fijo(1713));
        mesa.dibujar();
    });
})();
