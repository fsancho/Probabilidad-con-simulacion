/* La pieza «monedas»: dos filas de cien tiradas, una de verdad y otra inventada (Introducción).

       :::pieza monedas

   La inventada imita lo que hacen las personas: cambia de cara demasiadas veces y evita las rachas largas. Se elige cuál es la de verdad,
   y se enseñan las rachas más largas y los aciertos.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('monedas', function (div, p, L) {
        var filas, real, elegida, jugadas = 0, aciertos = 0;
        function deVerdad(u) { var f = []; for (var i = 0; i < 100; i++) f.push(u() < 0.5); return f; }
        function inventada(u) {
            var f = [u() < 0.5], racha = 1;
            for (var i = 1; i < 100; i++) { var cambia = racha >= 4 || u() < (racha === 1 ? 0.55 : racha === 2 ? 0.65 : 0.8); racha = cambia ? 1 : racha + 1; f.push(cambia ? !f[i - 1] : f[i - 1]); }
            return f;
        }
        function racha(f) { var m = [0, 0], k = 0; for (var i = 0; i < 100; i++) { k = i && f[i] === f[i - 1] ? k + 1 : 1; if (k > m[0]) m = [k, i]; } return m; }
        function nueva(u) { real = u() < 0.5 ? 0 : 1; filas = [inventada(u), inventada(u)]; filas[real] = deVerdad(u); elegida = -1; }
        function elegir(k) { if (elegida >= 0) return; elegida = k; jugadas++; if (k === real) aciertos++; }
        var mesa = window.mesaDeAzar(div, {
            alto: function (ancho) { return ancho > 560 ? 190 : 290; },
            dibujar: function (g, ancho, alto, c) {
                var col = ancho > 560 ? 50 : 25, filasDe = 100 / col, x0 = 24, d = (ancho - x0 - 8) / col, R = Math.min(d * 0.42, 7), salto = Math.min(d, 19);
                filas.forEach(function (f, k) {
                    var y0 = 14 + k * (alto / 2), m = racha(f);
                    g.fillStyle = c.texto; g.textAlign = 'left'; g.fillText((k ? 'B' : 'A') + (elegida >= 0 ? (k === real ? ' · de verdad' : ' · inventada') + ' · racha más larga: ' + m[0] : ''), 4, y0); g.textAlign = 'center';
                    f.forEach(function (cara, i) {
                        var x = x0 + d * (i % col) + d / 2, y = y0 + 20 + salto * Math.floor(i / col), marca = elegida >= 0 && i <= m[1] && i > m[1] - m[0];
                        g.beginPath(); g.arc(x, y, R, 0, 7); g.fillStyle = marca ? c.rojo : c.acento; g.strokeStyle = marca ? c.rojo : c.acento; g.lineWidth = 1.2;
                        if (cara) g.fill(); else g.stroke();
                    });
                });
            },
            info: function () {
                return (elegida < 0 ? '¿Cuál es la moneda de verdad?' : elegida === real ? '<b>Has acertado.</b>' : '<b>Era la otra.</b>') + ' ● cara, ○ cruz' +
                    (jugadas ? '<br>Aciertos: <b>' + aciertos + '</b> de ' + jugadas : '');
            },
            botones: [['La A', function () { elegir(0); }], ['La B', function () { elegir(1); }], ['Otras dos', function () { nueva(Math.random); }]]
        });
        nueva(window.mesaDeAzar.fijo(8)); mesa.dibujar();
    });
})();
