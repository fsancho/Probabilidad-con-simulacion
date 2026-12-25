/* La pieza «encuesta»: cien encuestas a la misma población, cada una con su intervalo (capítulo «Preguntar a mil para saber de
   millones»).

       :::pieza encuesta

   La verdad es el 52 % (la línea vertical). Un deslizador, a cuántas personas pregunta cada encuesta. En rojo, los intervalos que
   no contienen la verdad. Empieza con cien encuestas, siempre las mismas (es lo que se imprime).  */
(function () {
    'use strict';
    window.libroPiezas.registrar('encuesta', function (div, p, L) {
        var P = 0.52, lista, total = 0, fallos = 0;
        var valores = L.controles(div, {personas: {rango: {min: 100, max: 3000, paso: 100, inicio: 1000}}}, ['personas'], function () { total = fallos = 0; hacer(Math.random); mesa.dibujar(); });
        function falla(q) { return Math.abs(q - P) > 1.96 * Math.sqrt(q * (1 - q) / valores.personas); }
        function hacer(azar) {
            lista = [];
            for (var e = 0; e < 100; e++) {
                var k = 0; for (var i = 0; i < valores.personas; i++) { if (azar() < P) { k++; } }
                lista.push(k / valores.personas);
            }
            total += 100; fallos += lista.filter(falla).length;
        }
        var mesa = window.mesaDeAzar(div, {
            alto: function () { return 300; },
            dibujar: function (g, ancho, alto, c) {
                var base = alto - 22, M = 12, X = function (v) { return M + (ancho - 2 * M) * (v - 0.36) / 0.32; };
                g.strokeStyle = '#444'; g.setLineDash([4, 3]); g.beginPath(); g.moveTo(X(P), 4); g.lineTo(X(P), base); g.stroke(); g.setLineDash([]);
                lista.forEach(function (q, i) {
                    var m = 1.96 * Math.sqrt(q * (1 - q) / valores.personas), y = 7 + i * (base - 12) / 100;
                    g.strokeStyle = g.fillStyle = falla(q) ? c.rojo : c.acento; g.lineWidth = falla(q) ? 2 : 1; g.globalAlpha = falla(q) ? 1 : 0.55;
                    g.beginPath(); g.moveTo(Math.max(M, X(q - m)), y); g.lineTo(Math.min(ancho - M, X(q + m)), y); g.stroke();
                    g.beginPath(); g.arc(X(q), y, 1.6, 0, 2 * Math.PI); g.fill();
                });
                g.globalAlpha = 1; g.strokeStyle = '#999'; g.lineWidth = 1; g.fillStyle = c.texto;
                g.beginPath(); g.moveTo(M, base); g.lineTo(ancho - M, base); g.stroke();
                [0.4, 0.44, 0.48, 0.52, 0.56, 0.6, 0.64].forEach(function (v) { g.beginPath(); g.moveTo(X(v), base); g.lineTo(X(v), base + 4); g.stroke(); g.fillText(Math.round(100 * v) + ' %', X(v), base + 13); });
            },
            info: function () {
                return 'Cien encuestas a ' + valores.personas + ' personas; la verdad es el 52 %. Margen: <b>±' + L.formato(196 * Math.sqrt(P * (1 - P) / valores.personas), 0.1) + '</b> puntos' +
                    '<br>Intervalos que no contienen la verdad: <b>' + fallos + '</b> de ' + total + ' (' + L.formato(100 * fallos / total, 0.1) + ' %)';
            },
            botones: [['Otras cien encuestas', function () { hacer(Math.random); }]]
        });
        hacer(window.mesaDeAzar.fijo(1936));
        mesa.dibujar();
    });
})();
