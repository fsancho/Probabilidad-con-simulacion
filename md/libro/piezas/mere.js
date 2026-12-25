/* La pieza «mere»: las dos apuestas del caballero de Méré (capítulo «La apuesta del caballero de Méré»).

       :::pieza mere

   Arriba, la última partida, con sus dados; debajo, la proporción de partidas ganadas según se juega, para cada una de las
   dos apuestas. Empieza con 20 partidas de cada una, siempre las mismas (es lo que se imprime).  */
(function () {
    'use strict';
    window.libroPiezas.registrar('mere', function (div, p, L) {
        var J = [{nombre: 'Un 6 en 4 tiradas', n: 4, dados: 1}, {nombre: 'Un doble 6 en 24 tiradas', n: 24, dados: 2}];
        var cual = 0, u = window.mesaDeAzar.fijo(1654);
        J.forEach(function (j) { j.jugadas = 0; j.ganadas = 0; j.curva = []; j.ultima = []; });
        function jugar(j, veces, azar) {
            for (var v = 0; v < veces; v++) {
                var t = [], gana = false;
                for (var i = 0; i < j.n; i++) {
                    var a = 1 + Math.floor(6 * azar()), b = j.dados === 2 ? 1 + Math.floor(6 * azar()) : 6;
                    t.push(j.dados === 2 ? [a, b] : [a]);
                    if (a === 6 && b === 6) { gana = true; }
                }
                j.ultima = t; j.jugadas++; if (gana) { j.ganadas++; }
                j.curva.push([j.jugadas, j.ganadas / j.jugadas]);
            }
            if (j.curva.length > 4000) { j.curva = j.curva.filter(function (_, i) { return i % 2 === 1; }); }
        }
        var PUNTOS = {1: [[0, 0]], 2: [[-1, -1], [1, 1]], 3: [[-1, -1], [0, 0], [1, 1]], 4: [[-1, -1], [1, 1], [-1, 1], [1, -1]],
                      5: [[-1, -1], [1, 1], [-1, 1], [1, -1], [0, 0]], 6: [[-1, -1], [1, 1], [-1, 1], [1, -1], [-1, 0], [1, 0]]};
        function cara(g, x, y, lado, valor, premio, c) {
            g.fillStyle = premio ? c.rojo : '#fff'; g.strokeStyle = premio ? c.rojo : '#888'; g.lineWidth = 1;
            g.beginPath(); g.roundRect(x, y, lado, lado, lado / 6); g.fill(); g.stroke();
            g.fillStyle = premio ? '#fff' : '#333';
            PUNTOS[valor].forEach(function (q) { g.beginPath(); g.arc(x + lado / 2 + q[0] * lado * 0.26, y + lado / 2 + q[1] * lado * 0.26, lado * 0.09, 0, 2 * Math.PI); g.fill(); });
        }
        var mesa = window.mesaDeAzar(div, {
            alto: function () { return 270; },
            dibujar: function (g, ancho, alto, c) {
                var j = J[cual], i;
                if (cual === 0) {
                    j.ultima.forEach(function (t, k) { cara(g, ancho / 2 - 2 * 62 + k * 62 + 6, 20, 50, t[0], t[0] === 6, c); });
                } else {
                    var col = ancho > 470 ? 12 : 8, lado = Math.min(20, (ancho - 20) / col / 2.5), paso = 2.5 * lado, x0 = (ancho - col * paso) / 2;
                    j.ultima.forEach(function (t, k) {
                        var x = x0 + (k % col) * paso, y = 8 + Math.floor(k / col) * (lado + 10), si = t[0] === 6 && t[1] === 6;
                        cara(g, x, y, lado, t[0], si, c); cara(g, x + lado + 1, y, lado, t[1], si, c);
                    });
                }
                var M = 40, arriba = 112, abajo = alto - 22, max = Math.max(20, J[0].jugadas, J[1].jugadas);
                var X = function (n) { return M + (ancho - M - 14) * n / max; }, Y = function (f) { return abajo - (abajo - arriba) * (Math.min(0.7, Math.max(0.3, f)) - 0.3) / 0.4; };
                g.fillStyle = c.texto; g.strokeStyle = '#ddd';
                [0.3, 0.4, 0.5, 0.6, 0.7].forEach(function (f) {
                    g.strokeStyle = f === 0.5 ? '#666' : '#e2e2e2';
                    g.beginPath(); g.moveTo(M, Y(f)); g.lineTo(ancho - 14, Y(f)); g.stroke();
                    g.fillText(Math.round(100 * f) + ' %', M - 20, Y(f));
                });
                g.fillText('partidas jugadas: ' + max, ancho - 80, abajo + 12);
                for (i = 0; i < 2; i++) {
                    g.strokeStyle = i === 0 ? c.acento : '#b7791f'; g.lineWidth = i === cual ? 2.5 : 1.3; g.globalAlpha = i === cual ? 1 : 0.6;
                    g.beginPath();
                    J[i].curva.forEach(function (q, k) { g[k ? 'lineTo' : 'moveTo'](X(q[0]), Y(q[1])); });
                    g.stroke(); g.globalAlpha = 1;
                }
            },
            info: function () {
                return J.map(function (j, i) {
                    return '<span style="color:' + (i ? '#b7791f' : 'var(--acento)') + '">■</span> ' + j.nombre + ': ganadas <b>' + j.ganadas + '</b> de ' + j.jugadas + ' (<b>' + L.formato(100 * j.ganadas / j.jugadas, 0.1) + ' %</b>)';
                }).join('<br>');
            },
            botones: [
                ['Cambiar de apuesta', function () { cual = 1 - cual; }],
                ['Una partida', function () { jugar(J[cual], 1, Math.random); }],
                ['100 de cada una', function () { J.forEach(function (j) { jugar(j, 100, Math.random); }); }],
                ['5000 de cada una', function () { J.forEach(function (j) { jugar(j, 5000, Math.random); }); }]
            ]
        });
        J.forEach(function (j) { jugar(j, 20, u); });
        mesa.dibujar();
    });
})();
