/* La pieza «apuestas»: 100 € repartidos en varias monedas a la vez (capítulo «La misma media, distinto riesgo»).

       :::pieza apuestas partes=10

   Cada moneda sale cara con probabilidad 1/2 y entonces devuelve 2.20 € por euro; si sale cruz, se pierde lo puesto. El
   lector elige en cuántas partes reparte los 100 €. El histograma cuenta las noches por lo que se ha ganado o perdido. Al
   mover el deslizador se juegan 300 noches con el nuevo reparto, y las anteriores quedan en gris, para comparar. Empieza con 100 noches ya jugadas,
   siempre las mismas (es lo que se imprime).  */
(function () {
    'use strict';
    window.libroPiezas.registrar('apuestas', function (div, p, L) {
        var inicio = Math.max(1, Math.min(200, Math.round(p.partes && p.partes.numero ? p.partes.numero : 10)));
        var noches = [], anteriores = [], partesNoches = inicio, partesAnteriores = 0, movido = 0, ANCHO = 5;      // (casillas de 5 €)
        var valores = L.controles(div, {partes: {rango: {min: 1, max: 200, paso: 1, inicio: inicio}}}, ['partes'], function () {
            // (mientras se arrastra, el gris sigue siendo el reparto de antes de empezar a mover)
            if (Date.now() - movido > 800) { anteriores = noches; partesAnteriores = partesNoches; }
            movido = Date.now();
            noches = [];
            jugar(300);
            dibujar();
        });
        var caja = document.createElement('div'), lienzo = document.createElement('canvas');
        caja.className = 'pieza-grafica';
        lienzo.style.cursor = 'default';
        lienzo.setAttribute('role', 'img');
        caja.append(lienzo);
        var info = document.createElement('div');
        info.className = 'pieza-leyenda pieza-grafo-info';
        var botones = document.createElement('div');
        botones.className = 'pieza-controles';
        div.append(caja, info, botones);

        function jugar(cuantas, azar) {
            azar = azar || Math.random;
            partesNoches = valores.partes;
            for (var i = 0; i < cuantas; i++) {
                var caras = 0;
                for (var j = 0; j < partesNoches; j++) { if (azar() < 0.5) { caras++; } }
                noches.push(100 * (2.2 * caras / partesNoches - 1));
            }
        }
        [['Jugar 1 noche', 1], ['Jugar 100 noches', 100], ['Jugar 1000 noches', 1000]].forEach(function (x) {
            var b = document.createElement('button');
            b.type = 'button'; b.className = 'pieza-boton'; b.textContent = x[0];
            b.addEventListener('click', function () { jugar(x[1]); dibujar(); });
            botones.append(b);
        });
        function casillas(lista) {
            var c = {};
            lista.forEach(function (v) { var k = Math.floor((v + 1e-9) / ANCHO); c[k] = (c[k] || 0) + 1 / lista.length; });
            return c;
        }
        function perdidas(lista) { return lista.filter(function (v) { return v < -1e-9; }).length / lista.length; }

        function dibujar() {
            var ancho = Math.max(260, Math.round(caja.clientWidth || 600)), alto = Math.round(Math.max(170, ancho * 0.36)), M = 16;
            var dpr = Math.max(2, window.devicePixelRatio || 1);
            lienzo.width = ancho * dpr; lienzo.height = alto * dpr;
            lienzo.style.aspectRatio = ancho + ' / ' + alto;
            var g = lienzo.getContext('2d');
            g.setTransform(dpr, 0, 0, dpr, 0, 0);
            g.clearRect(0, 0, ancho, alto);
            var acento = getComputedStyle(div).getPropertyValue('--acento').trim() || '#1d3a5f', rojo = '#c0392b';
            var base = alto - 24, techo = 20;
            var X = function (v) { return M + (ancho - 2 * M) * (v + 105) / 235; };
            var ahora = casillas(noches), antes = casillas(anteriores), max = 0.1;
            [ahora, antes].forEach(function (c) { Object.keys(c).forEach(function (k) { max = Math.max(max, c[k]); }); });
            var A = function (f) { return (base - techo) * f / max; };
            Object.keys(antes).forEach(function (k) {
                g.fillStyle = '#d5d8dd';
                g.fillRect(X(k * ANCHO), base - A(antes[k]), X(ANCHO) - X(0) - 1, A(antes[k]));
            });
            Object.keys(ahora).forEach(function (k) {
                g.globalAlpha = 0.75; g.fillStyle = k < 0 ? rojo : acento;
                g.fillRect(X(k * ANCHO), base - A(ahora[k]), X(ANCHO) - X(0) - 1, A(ahora[k]));
                g.globalAlpha = 1;
            });
            g.strokeStyle = '#999'; g.lineWidth = 1;
            g.beginPath(); g.moveTo(M, base); g.lineTo(ancho - M, base); g.stroke();
            g.fillStyle = '#666'; g.font = '11px system-ui, sans-serif'; g.textAlign = 'center'; g.textBaseline = 'middle';
            [-100, -50, 0, 50, 100].forEach(function (v) {
                g.beginPath(); g.moveTo(X(v), base); g.lineTo(X(v), base + 4); g.stroke();
                g.fillText((v > 0 ? '+' : v < 0 ? '−' : '') + Math.abs(v) + ' €', X(v), base + 14);
            });
            g.strokeStyle = '#444'; g.setLineDash([4, 3]);
            g.beginPath(); g.moveTo(X(10), techo - 6); g.lineTo(X(10), base); g.stroke(); g.setLineDash([]);
            g.fillStyle = '#444'; g.textAlign = 'left'; g.fillText('media: +10 €', X(10) + 4, techo - 10);
            var pct = function (f) { return L.formato(100 * f, 0.1) + ' %'; };
            var texto = 'Cada noche, ' + valores.partes + (valores.partes === 1 ? ' moneda' : ' monedas') + ' de ' +
                        L.formato(100 / valores.partes, 0.01) + ' €';
            if (noches.length) {
                var media = noches.reduce(function (a, b) { return a + b; }, 0) / noches.length;
                texto += '<br>Noches: <b>' + noches.length + '</b> · ganancia media: <b>' + L.formato(media, 0.1) +
                         ' €</b> · noches en que pierdes: <b>' + pct(perdidas(noches)) + '</b>';
            }
            if (anteriores.length) {
                texto += '<br>En gris, el reparto anterior (' + partesAnteriores + '): perdías el ' + pct(perdidas(anteriores)) + ' de las noches';
            }
            info.innerHTML = texto;
            lienzo.setAttribute('aria-label', 'Ganancias de ' + noches.length + ' noches con ' + valores.partes + ' monedas');
        }

        var s = 11;                                   // (las 100 primeras noches, siempre las mismas)
        jugar(100, function () { s = (s * 16807) % 2147483647; return s / 2147483647; });
        dibujar();
        if (window.ResizeObserver) {
            var visto = 0;
            new ResizeObserver(function () { if (caja.clientWidth && caja.clientWidth !== visto) { visto = caja.clientWidth; dibujar(); } }).observe(caja);
        }
    });
})();
