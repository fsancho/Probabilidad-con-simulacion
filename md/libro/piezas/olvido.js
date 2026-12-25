/* La pieza «olvido»: una web de seis páginas y quien la recorre pulsando enlaces al azar (capítulo «Olvidar el principio»).

       :::pieza olvido

   Un deslizador, los pasos. A la izquierda, la web, con cada página del tamaño de la probabilidad de estar en ella si se empezó en la
   primera elegida; a la derecha, esa probabilidad para dos comienzos distintos. Sin azar: se calculan paso a paso. El botón cambia la segunda salida.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('olvido', function (div, p, L) {
        var N = ['Portada', 'Blog', 'Tienda', 'Ayuda', 'Fotos', 'Contacto'], E = [[1, 2, 3], [0, 4], [0, 3], [0, 5], [1], [0]];
        var XY = [[0.5, 0.42], [0.14, 0.3], [0.5, 0.86], [0.86, 0.66], [0.14, 0.86], [0.86, 0.14]], a = 0, b = 4;
        var valores = L.controles(div, {pasos: {rango: {min: 0, max: 25, paso: 1, inicio: 3}}}, ['pasos'], function () { mesa.dibujar(); });
        function reparto(inicio, n) {
            var r = N.map(function (_, i) { return i === inicio ? 1 : 0; });
            while (n-- > 0) { var s = [0, 0, 0, 0, 0, 0]; E.forEach(function (d, x) { d.forEach(function (y) { s[y] += r[x] / d.length; }); }); r = s; }
            return r;
        }
        var mesa = window.mesaDeAzar(div, {
            alto: function (ancho) { return ancho > 520 ? 260 : 470; },
            dibujar: function (g, ancho, alto, c) {
                var junto = ancho > 520, W = junto ? ancho * 0.48 : ancho, H = junto ? alto : 250, naranja = '#b7791f';
                var ra = reparto(a, valores.pasos), rb = reparto(b, valores.pasos);
                var X = function (i) { return 20 + XY[i][0] * (W - 40); }, Y = function (i) { return 10 + XY[i][1] * (H - 36); };
                var R = function (i) { return 7 + 34 * Math.sqrt(ra[i]) * 0.8; };
                g.lineWidth = 1.2; g.strokeStyle = g.fillStyle = '#9aa3ad';
                E.forEach(function (d, x) {
                    d.forEach(function (y) {
                        var dx = X(y) - X(x), dy = Y(y) - Y(x), l = Math.hypot(dx, dy), ux = dx / l, uy = dy / l, o = E[y].indexOf(x) >= 0 ? 4 : 0;
                        var x0 = X(x) + ux * R(x) - uy * o, y0 = Y(x) + uy * R(x) + ux * o, x1 = X(y) - ux * (R(y) + 3) - uy * o, y1 = Y(y) - uy * (R(y) + 3) + ux * o;
                        g.beginPath(); g.moveTo(x0, y0); g.lineTo(x1, y1); g.stroke();
                        g.beginPath(); g.moveTo(x1, y1); g.lineTo(x1 - 7 * ux - 3.5 * uy, y1 - 7 * uy + 3.5 * ux); g.lineTo(x1 - 7 * ux + 3.5 * uy, y1 - 7 * uy - 3.5 * ux); g.fill();
                    });
                });
                N.forEach(function (n, i) {
                    g.fillStyle = c.acento; g.beginPath(); g.arc(X(i), Y(i), R(i), 0, 2 * Math.PI); g.fill();
                    g.strokeStyle = '#fff'; g.lineWidth = 4; g.strokeText(n, X(i), Y(i) + R(i) + 9);
                    g.fillStyle = '#333'; g.fillText(n, X(i), Y(i) + R(i) + 9);
                });
                var x0 = junto ? W + 74 : 70, y0 = junto ? 14 : H + 12, A = ancho - x0 - 48, h = 36;
                N.forEach(function (n, i) {
                    var y = y0 + i * h;
                    g.fillStyle = '#333'; g.textAlign = 'right'; g.fillText(n, x0 - 6, y + 11); g.textAlign = 'left';
                    [[ra, c.acento, 0], [rb, naranja, 12]].forEach(function (q) {
                        g.fillStyle = q[1]; g.fillRect(x0, y + q[2], Math.max(1, A * q[0][i]), 10);
                        g.fillStyle = c.texto; g.fillText(L.formato(100 * q[0][i], 0.1) + ' %', x0 + A * q[0][i] + 4, y + q[2] + 5);
                    });
                    g.textAlign = 'center';
                });
            },
            info: function () {
                var ra = reparto(a, valores.pasos), rb = reparto(b, valores.pasos), d = 0;
                ra.forEach(function (x, i) { d += Math.max(0, x - rb[i]); });
                return 'Tras <b>' + valores.pasos + '</b> pasos. <span style="color:var(--acento)">■</span> si se empezó en ' + N[a] + '; <span style="color:#b7791f">■</span> si se empezó en ' + N[b] +
                    '<br>Diferencia entre los dos repartos: <b>' + L.formato(100 * d, 0.1) + ' %</b>';
            },
            botones: [['Cambiar el segundo comienzo', function () { b = b % 5 + 1; }]]
        });
        mesa.dibujar();
    });
})();
