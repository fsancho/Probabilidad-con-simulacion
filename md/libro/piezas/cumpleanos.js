/* La pieza «cumpleanos»: van entrando personas en una sala hasta que dos cumplen años el mismo día (capítulo «Cumpleaños
   repetidos»).

       :::pieza cumpleanos

   A la izquierda, el año, un cuadro por día, con las personas que han entrado; a la derecha, cuántas personas han hecho
   falta en cada sala. Empieza con una sala terminada y 30 anotadas, siempre las mismas (es lo que se imprime).  */
(function () {
    'use strict';
    window.libroPiezas.registrar('cumpleanos', function (div, p, L) {
        var DIAS = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31], MESES = 'EFMAMJJASOND', u = window.mesaDeAzar.fijo(77);
        var MES = ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'];
        var sala, repetido, salas = [];
        function nueva() { sala = []; repetido = 0; }
        function entra(azar) {
            if (repetido) { nueva(); }
            var d = 1 + Math.floor(365 * azar());
            if (sala.indexOf(d) >= 0) { repetido = d; }
            sala.push(d);
            if (repetido) { salas.push(sala.length); }
        }
        function completa(azar) { do { entra(azar); } while (!repetido); }
        function fecha(d) { var m = 0; while (d > DIAS[m]) { d -= DIAS[m]; m++; } return [d, m]; }
        var mesa = window.mesaDeAzar(div, {
            alto: function (ancho) { return ancho > 520 ? 210 : 400; },
            dibujar: function (g, ancho, alto, c) {
                var junto = ancho > 520, W = junto ? ancho * 0.56 : ancho, q = Math.min((W - 34) / 31, 14), x0 = 22, y0 = 12;
                for (var m = 0; m < 12; m++) {
                    g.fillStyle = c.texto; g.fillText(MESES[m], 10, y0 + m * (q + 2) + q / 2);
                    for (var d = 0; d < DIAS[m]; d++) { g.fillStyle = '#eceef1'; g.fillRect(x0 + d * q, y0 + m * (q + 2), q - 1.5, q); }
                }
                sala.forEach(function (d) {
                    var f = fecha(d);
                    g.fillStyle = d === repetido ? c.rojo : c.acento;
                    g.fillRect(x0 + (f[0] - 1) * q, y0 + f[1] * (q + 2), q - 1.5, q);
                });
                var X0 = junto ? W + 14 : 20, A = ancho - X0 - 10, base = alto - 22, techo = junto ? 14 : 12 * (q + 2) + 30, max = 80, paso = 4, cuenta = [], alta = 4;
                salas.forEach(function (n) { var k = Math.floor((Math.min(n, max - 1)) / paso); cuenta[k] = (cuenta[k] || 0) + 1; alta = Math.max(alta, cuenta[k]); });
                var X = function (v) { return X0 + A * v / max; };
                cuenta.forEach(function (n, k) { g.fillStyle = c.acento; g.globalAlpha = 0.7; g.fillRect(X(k * paso), base - (base - techo) * n / alta, X(paso) - X(0) - 1, (base - techo) * n / alta); g.globalAlpha = 1; });
                g.strokeStyle = '#999'; g.beginPath(); g.moveTo(X0, base); g.lineTo(X0 + A, base); g.stroke();
                g.fillStyle = c.texto;
                [0, 20, 40, 60].forEach(function (v) { g.beginPath(); g.moveTo(X(v), base); g.lineTo(X(v), base + 4); g.stroke(); g.fillText(v, X(v), base + 13); });
                g.textAlign = 'right'; g.fillText('personas', X0 + A, base + 13); g.textAlign = 'center';
            },
            info: function () {
                var f = repetido && fecha(repetido), t = 'En la sala hay <b>' + sala.length + '</b> ' + (sala.length === 1 ? 'persona' : 'personas') +
                    (repetido ? ', y dos cumplen años el <b>' + f[0] + ' de ' + MES[f[1]] + '</b>' : ', sin repeticiones');
                var o = salas.slice().sort(function (a, b) { return a - b; });
                if (o.length) { t += '<br>Salas: <b>' + o.length + '</b> · la mitad ha necesitado <b>' + o[Math.floor((o.length - 1) / 2)] + '</b> personas o menos · la que más, ' + o[o.length - 1]; }
                return t;
            },
            botones: [
                ['Entra una persona', function () { entra(Math.random); }],
                ['Hasta que coincidan', function () { if (repetido) { nueva(); } completa(Math.random); }],
                ['1000 salas', function () { for (var i = 0; i < 1000; i++) { nueva(); completa(Math.random); } }]
            ]
        });
        for (var i = 0; i < 30; i++) { nueva(); completa(u); }
        mesa.dibujar();
    });
})();
