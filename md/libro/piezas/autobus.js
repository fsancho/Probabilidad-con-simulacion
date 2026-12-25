/* La pieza «autobus»: 24 autobuses en 4 horas, y viajeros que llegan en un momento cualquiera (capítulo «El autobús que
   siempre tarda»).

       :::pieza autobus

   Con horario, pasa uno cada 10 minutos justos; al azar, los mismos 24, esparcidos. El tiempo se cierra sobre sí mismo (tras las 4
   horas vuelve a empezar), para que el hueco medio sea de 10 minutos exactos. Empieza con 40 viajeros, siempre los
   mismos (es lo que se imprime).  */
(function () {
    'use strict';
    window.libroPiezas.registrar('autobus', function (div, p, L) {
        var TOTAL = 240, N = 24, FILAS = 4, alAzar = true, u = window.mesaDeAzar.fijo(4242);
        var buses, ultimo, cuenta;
        function dia(azar) {
            buses = [];
            for (var i = 0; i < N; i++) { buses.push(alAzar ? TOTAL * azar() : 10 * i + 5); }
            buses.sort(function (a, b) { return a - b; });
            ultimo = [];
        }
        function limpiar() { cuenta = {n: 0, espera: 0, hueco: 0}; }
        function llegar(cuantos, azar) {
            ultimo = [];
            for (var i = 0; i < cuantos; i++) {
                var t = TOTAL * azar(), k = 0;
                while (k < N && buses[k] < t) { k++; }
                var sig = k < N ? buses[k] : buses[0] + TOTAL, ant = k > 0 ? buses[k - 1] : buses[N - 1] - TOTAL;
                cuenta.n++; cuenta.espera += sig - t; cuenta.hueco += sig - ant;
                ultimo.push([t, ant, sig]);
            }
            ultimo = ultimo.slice(-300);
        }
        var mesa = window.mesaDeAzar(div, {
            alto: function () { return 224; },
            dibujar: function (g, ancho, alto, c) {
                var M = 34, W = ancho - M - 12, tramo = TOTAL / FILAS;
                var fila = function (t) { return Math.min(FILAS - 1, Math.floor(t / tramo)); };
                var X = function (t, f) { return M + W * (t - f * tramo) / tramo; }, Y = function (f) { return 30 + f * 54; };
                function banda(a, b) {                    // un hueco, que puede ocupar dos filas o dar la vuelta
                    for (var f = 0; f < FILAS; f++) {
                        [-TOTAL, 0, TOTAL].forEach(function (v) {
                            var x0 = Math.max(a + v, f * tramo), x1 = Math.min(b + v, (f + 1) * tramo);
                            if (x1 > x0) { g.fillRect(X(x0, f), Y(f) - 9, X(x1, f) - X(x0, f), 18); }
                        });
                    }
                }
                if (ultimo.length === 1) { g.fillStyle = '#f0d9b5'; banda(ultimo[0][1], ultimo[0][2]); }
                for (var f = 0; f < FILAS; f++) {
                    g.strokeStyle = '#999'; g.lineWidth = 1;
                    g.beginPath(); g.moveTo(M, Y(f)); g.lineTo(M + W, Y(f)); g.stroke();
                    g.fillStyle = c.texto; g.fillText((8 + f) + ':00', M - 18, Y(f));
                }
                g.strokeStyle = c.acento; g.lineWidth = 3;
                buses.forEach(function (b) { var f = fila(b); g.beginPath(); g.moveTo(X(b, f), Y(f) - 12); g.lineTo(X(b, f), Y(f) + 5); g.stroke(); });
                g.fillStyle = c.rojo; g.globalAlpha = ultimo.length > 60 ? 0.35 : 0.85;
                ultimo.forEach(function (v) { var f = fila(v[0]); g.beginPath(); g.arc(X(v[0], f), Y(f) + 14, 3, 0, 2 * Math.PI); g.fill(); });
                g.globalAlpha = 1;
            },
            info: function () {
                var m = function (x) { return '<b>' + L.formato(x / cuenta.n, 0.1) + '</b> min'; };
                return (alAzar ? 'Autobuses al azar' : 'Autobuses con horario') + ': 24 en 4 horas, uno cada <b>10</b> min de media. En rojo, los viajeros.' +
                    (cuenta.n ? '<br>Viajeros: <b>' + cuenta.n + '</b> · espera media: ' + m(cuenta.espera) + ' · hueco en que han caído, de media: ' + m(cuenta.hueco) : '<br>Aún no ha llegado nadie.');
            },
            botones: [
                ['Llega 1 viajero', function () { llegar(1, Math.random); }],
                ['Llegan 100', function () { llegar(100, Math.random); }],
                ['50 días más', function () { for (var i = 0; i < 50; i++) { dia(Math.random); llegar(100, Math.random); } }],
                ['Con horario', function (b) { alAzar = !alAzar; b.textContent = alAzar ? 'Con horario' : 'Al azar'; limpiar(); dia(Math.random); }]
            ]
        });
        limpiar(); dia(u); llegar(40, u);
        mesa.dibujar();
    });
})();
