/* La pieza «ruina»: de 50 € a 100 € en la ruleta, apostando siempre lo mismo (capítulo «La ruina del jugador»).

       :::pieza ruina

   Se elige la apuesta (1, 5, 10 o 50 €). Arriba, el dinero durante las últimas partidas (la última, más marcada); debajo, cuántas veces se ha
   llegado con cada apuesta. Empieza con ocho partidas de 5 €, siempre las mismas (es lo que se imprime).  */
(function () {
    'use strict';
    window.libroPiezas.registrar('ruina', function (div, p, L) {
        var APUESTAS = [1, 5, 10, 50], cual = 1, cuenta = {}, ultimas = [];
        APUESTAS.forEach(function (a) { cuenta[a] = [0, 0]; });
        function partida(azar, guarda) {
            var a = APUESTAS[cual], d = 50, h = [50];
            while (d > 0 && d < 100) { d += azar() < 18 / 37 ? a : -a; if (guarda) { h.push(d); } }
            cuenta[a][0]++; if (d >= 100) { cuenta[a][1]++; }
            if (guarda) { ultimas.push(h); ultimas = ultimas.slice(-8); }
        }
        var mesa = window.mesaDeAzar(div, {
            alto: function () { return 220; },
            dibujar: function (g, ancho, alto, c) {
                var M = 42, base = alto - 24, max = 20;
                ultimas.forEach(function (h) { max = Math.max(max, h.length - 1); });
                var X = function (k) { return M + (ancho - M - 12) * k / max; }, Y = function (d) { return base - (base - 12) * d / 100; };
                g.lineWidth = 1;
                [0, 50, 100].forEach(function (d) {
                    g.strokeStyle = d === 50 ? '#ddd' : '#777'; g.beginPath(); g.moveTo(M, Y(d)); g.lineTo(ancho - 12, Y(d)); g.stroke();
                    g.fillStyle = c.texto; g.fillText(d + ' €', 20, Y(d));
                });
                ultimas.forEach(function (h, i) {
                    var fin = h[h.length - 1] >= 100, ult = i === ultimas.length - 1;
                    g.strokeStyle = fin ? '#2e7d32' : c.rojo; g.globalAlpha = ult ? 1 : 0.35; g.lineWidth = ult ? 1.8 : 1;
                    g.beginPath(); h.forEach(function (d, k) { g[k ? 'lineTo' : 'moveTo'](X(k), Y(d)); }); g.stroke();
                });
                g.globalAlpha = 1; g.fillStyle = c.texto; g.textAlign = 'right';
                g.fillText(max + ' apuestas', ancho - 12, base + 13);
            },
            info: function () {
                return 'Apuestas de <b>' + APUESTAS[cual] + ' €</b>. En verde, las partidas que llegan a 100 €; en rojo, las que lo pierden todo.<br>' +
                    APUESTAS.filter(function (a) { return cuenta[a][0]; }).map(function (a) {
                        return 'De ' + a + ' €: llegan <b>' + cuenta[a][1] + '</b> de ' + cuenta[a][0] + ' (' + L.formato(100 * cuenta[a][1] / cuenta[a][0], 0.1) + ' %)';
                    }).join(' · ');
            },
            botones: [
                ['Una partida', function () { partida(Math.random, true); }],
                ['500 partidas', function () { for (var i = 0; i < 499; i++) { partida(Math.random, false); } partida(Math.random, true); }]
            ].concat(APUESTAS.map(function (a, i) {
                return ['De ' + a + ' €', function () { cual = i; ultimas = []; for (var k = 0; k < 8; k++) { partida(Math.random, true); } }];
            }))
        });
        var u = window.mesaDeAzar.fijo(52);
        for (var i = 0; i < 8; i++) { partida(u, true); }
        mesa.dibujar();
    });
})();
