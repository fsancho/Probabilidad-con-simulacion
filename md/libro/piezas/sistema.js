/* La pieza «sistema»: doblar la apuesta en la ruleta (capítulo «No hay sistema que gane»).

       :::pieza sistema

   Se entra con 511 €. Se apuesta 1 € a rojo y se dobla al perder; la noche acaba con 100 € ganados o tras nueve fallos seguidos, cuando ya no
   se puede doblar. Se ve el dinero de la última noche y se cuentan todas: cuántas se ganan y cuánto se gana de media.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('sistema', function (div, p, L) {
        var N = 0, buenas = 0, total = 0, ultima = [], DINERO = 511, META = 100;
        function noche(u) {
            var d = DINERO, a = 1, h = [d];
            while (d < DINERO + META && a <= d && a <= 256) { if (u() < 18 / 37) { d += a; a = 1; } else { d -= a; a *= 2; } h.push(d); }
            N++; total += d - DINERO; if (d >= DINERO + META) buenas++;
            ultima = h;
        }
        function varias(n, u) { while (n-- > 0) noche(u || Math.random); mesa.dibujar(); }
        var mesa = window.mesaDeAzar(div, {
            alto: function () { return 250; },
            dibujar: function (g, ancho, alto, c) {
                var x0 = 48, W = ancho - x0 - 16, H = alto - 34, y0 = 10, max = 640;
                var Y = function (d) { return y0 + H * (1 - d / max); }, X = function (i) { return x0 + W * i / Math.max(40, ultima.length - 1); };
                g.textAlign = 'right'; g.fillStyle = c.texto; g.strokeStyle = '#d5d9de'; g.lineWidth = 1;
                [0, 200, 400, 600].forEach(function (d) { g.beginPath(); g.moveTo(x0, Y(d)); g.lineTo(x0 + W, Y(d)); g.stroke(); g.fillText(d + ' €', x0 - 6, Y(d)); });
                g.strokeStyle = c.gris; g.setLineDash([4, 4]); g.beginPath(); g.moveTo(x0, Y(DINERO)); g.lineTo(x0 + W, Y(DINERO)); g.stroke(); g.setLineDash([]);
                var gana = ultima[ultima.length - 1] >= DINERO + META;
                g.strokeStyle = gana ? c.acento : c.rojo; g.lineWidth = 1.6; g.beginPath();
                ultima.forEach(function (d, i) { if (i) g.lineTo(X(i), Y(d)); else g.moveTo(X(i), Y(d)); });
                g.stroke(); g.textAlign = 'center'; g.fillStyle = c.texto; g.fillText('tiradas de la última noche: ' + (ultima.length - 1), x0 + W / 2, alto - 8);
            },
            info: function () {
                return 'Noches: <b>' + N + '</b> · con 100 € de ganancia: <b>' + L.formato(100 * buenas / N, 0.1) + ' %</b>' +
                    '<br>Ganancia media por noche: <b>' + L.formato(total / N, 0.1) + ' €</b>';
            },
            botones: [['Otra noche', function () { varias(1); }], ['Diez mil noches', function () { varias(10000); }], ['Empezar de nuevo', function () { N = buenas = total = 0; varias(1); }]]
        });
        var u = window.mesaDeAzar.fijo(7); noche(u);
        for (var k = 0; k < 200 && !(N >= 8 && ultima[ultima.length - 1] < DINERO && ultima.length > 90); k++) noche(u);
        mesa.dibujar();
    });
})();
