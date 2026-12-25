/* La pieza «positivos»: mil personas, una prueba y quiénes dan positivo (capítulo «Un positivo que casi nunca lo es»).

       :::pieza positivos

   Tres deslizadores: enfermas de cada mil, cuánto detecta la prueba (%) y cuántas sanas dan positivo (%). Arriba, las
   mil personas; debajo, solo las que han dado positivo, que es el grupo en el que hay que mirar. Sin azar: se dibuja
   lo que se espera, redondeado a personas enteras.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('positivos', function (div, p, L) {
        var valores = L.controles(div, {
            enfermas: {rango: {min: 1, max: 500, paso: 1, inicio: 1}},
            detecta: {rango: {min: 50, max: 100, paso: 1, inicio: 99}},
            falsos: {rango: {min: 0, max: 30, paso: 1, inicio: 5}}
        }, ['enfermas', 'detecta', 'falsos'], function () { mesa.dibujar(); });
        function cuentas() {
            var e = valores.enfermas, ve = Math.round(e * valores.detecta / 100), fp = Math.round((1000 - e) * valores.falsos / 100);
            return {e: e, ve: ve, fp: fp};
        }
        var mesa = window.mesaDeAzar(div, {
            alto: function (ancho) { var col = ancho > 520 ? 50 : 40, q = Math.min(13, (ancho - 10) / col); return (1000 / col) * q + 50 + 5 * q + 26; },
            dibujar: function (g, ancho, alto, c) {
                var k = cuentas(), col = ancho > 520 ? 50 : 40, q = Math.min(13, (ancho - 10) / col), x0 = (ancho - col * q) / 2, y0 = 4;
                function persona(x, y, enferma, positivo) {
                    g.fillStyle = enferma ? c.rojo : '#cfd6de'; g.beginPath(); g.arc(x + q / 2, y + q / 2, q * 0.33, 0, 2 * Math.PI); g.fill();
                    if (positivo) { g.strokeStyle = '#222'; g.lineWidth = 1.4; g.strokeRect(x + 0.8, y + 0.8, q - 1.6, q - 1.6); }
                }
                // (las enfermas, al principio; los falsos positivos, repartidos entre las sanas)
                var sanas = 1000 - k.e, puestos = 0;
                for (var i = 0; i < 1000; i++) {
                    var enf = i < k.e, pos = enf ? i < k.ve : false;
                    if (!enf) { var j = i - k.e, toca = Math.floor((j + 1) * k.fp / sanas); if (toca > puestos) { pos = true; puestos = toca; } }
                    persona(x0 + (i % col) * q, y0 + Math.floor(i / col) * q, enf, pos);
                }
                var y1 = y0 + (1000 / col) * q + 34, total = k.ve + k.fp, porFila = Math.max(col, Math.ceil(total / 5)), qq = col * q / porFila, guarda = q;
                g.fillStyle = c.texto; g.textAlign = 'left'; g.fillText('Solo quienes han dado positivo:', x0, y1 - 14); g.textAlign = 'center';
                q = Math.min(guarda, qq);
                for (i = 0; i < total; i++) { persona(x0 + (i % porFila) * q, y1 + Math.floor(i / porFila) * q, i < k.ve, false); }
            },
            info: function () {
                var k = cuentas(), t = k.ve + k.fp;
                return 'En rojo, las enfermas; con un cuadro, las que dan positivo.<br>De 1000 personas, <b>' + k.e + '</b> con la enfermedad y <b>' + t + '</b> positivos: <b>' + k.ve + '</b> con la enfermedad y <b>' + k.fp + '</b> sin ella.' +
                    (t ? '<br>De quienes dan positivo, tienen la enfermedad el <b>' + L.formato(100 * k.ve / t, 0.1) + ' %</b>' : '');
            }
        });
        mesa.dibujar();
    });
})();
