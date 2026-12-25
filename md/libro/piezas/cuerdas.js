/* La pieza «cuerdas»: tres maneras de elegir una cuerda al azar (capítulo «Elegir una cuerda al azar»; la paradoja de
   Bertrand).

       :::pieza cuerdas metodo=extremos        (o radio, o centro)

   A la izquierda, las cuerdas (en rojo, las más largas que el lado del triángulo equilátero inscrito); a la derecha, solo
   sus puntos medios, que es donde se ve que los tres métodos no reparten igual. Debajo, la proporción de largas de cada
   método, que se conserva al cambiar. Empieza con 60 cuerdas, siempre las mismas (es lo que se imprime).  */
(function () {
    'use strict';
    window.libroPiezas.registrar('cuerdas', function (div, p, L) {
        // cada método da una cuerda por el ángulo de su perpendicular y su distancia al centro (el radio vale 1)
        var METODOS = {
            extremos: {nombre: 'Dos puntos del borde', elegir: function (u) { return [2 * Math.PI * u(), Math.abs(Math.cos(Math.PI * u()))]; }},
            radio: {nombre: 'Un punto de un radio', elegir: function (u) { return [2 * Math.PI * u(), u()]; }},
            centro: {nombre: 'Un punto medio', elegir: function (u) { return [2 * Math.PI * u(), Math.sqrt(u())]; }}
        };
        var metodo = p.metodo && METODOS[p.metodo.texto] ? p.metodo.texto : 'extremos';
        var datos = {extremos: [], radio: [], centro: []};

        var fila = document.createElement('div'), caja = document.createElement('div'), lienzo = document.createElement('canvas');
        fila.className = 'pieza-controles';
        caja.className = 'pieza-grafica';
        lienzo.style.cursor = 'default';
        lienzo.setAttribute('role', 'img');
        caja.append(lienzo);
        var info = document.createElement('div');
        info.className = 'pieza-leyenda pieza-grafo-info';
        var botones = document.createElement('div');
        botones.className = 'pieza-controles';
        div.append(fila, caja, info, botones);

        var pestanas = {};
        function boton(donde, texto, accion) {
            var b = document.createElement('button');
            b.type = 'button'; b.className = 'pieza-boton'; b.textContent = texto;
            b.addEventListener('click', function () { accion(); dibujar(); });
            donde.append(b);
            return b;
        }
        Object.keys(METODOS).forEach(function (m) {
            pestanas[m] = boton(fila, METODOS[m].nombre, function () { metodo = m; if (!datos[m].length) { anadir(60); } });
        });
        function anadir(cuantas, azar) {
            for (var i = 0; i < cuantas; i++) { datos[metodo].push(METODOS[metodo].elegir(azar || Math.random)); }
        }
        boton(botones, 'Una cuerda', function () { anadir(1); });
        boton(botones, '100 cuerdas', function () { anadir(100); });
        boton(botones, '1000 cuerdas', function () { anadir(1000); });
        boton(botones, 'Borrar', function () { datos[metodo] = []; });
        function largas(l) { return l.filter(function (c) { return c[1] < 0.5; }).length; }

        function dibujar() {
            var ancho = Math.max(260, Math.round(caja.clientWidth || 600)), R = Math.min(150, (ancho - 40) / 4), alto = Math.round(2 * R + 16);
            var dpr = Math.max(2, window.devicePixelRatio || 1);
            lienzo.width = ancho * dpr; lienzo.height = alto * dpr;
            lienzo.style.aspectRatio = ancho + ' / ' + alto;
            var g = lienzo.getContext('2d');
            g.setTransform(dpr, 0, 0, dpr, 0, 0);
            g.clearRect(0, 0, ancho, alto);
            var acento = getComputedStyle(div).getPropertyValue('--acento').trim() || '#1d3a5f', rojo = '#c0392b';
            var x1 = ancho / 2 - R - 10, x2 = ancho / 2 + R + 10, y = alto / 2, todas = datos[metodo];
            var ultimas = todas.slice(-400), puntos = todas.slice(-6000);
            g.globalAlpha = Math.max(0.12, Math.min(0.7, 40 / Math.max(1, ultimas.length)));
            ultimas.forEach(function (c) {
                var h = Math.sqrt(1 - c[1] * c[1]), cx = Math.cos(c[0]), sx = Math.sin(c[0]);
                g.strokeStyle = c[1] < 0.5 ? rojo : acento; g.lineWidth = 1.2;
                g.beginPath();
                g.moveTo(x1 + R * (c[1] * cx - h * sx), y - R * (c[1] * sx + h * cx));
                g.lineTo(x1 + R * (c[1] * cx + h * sx), y - R * (c[1] * sx - h * cx));
                g.stroke();
            });
            g.globalAlpha = Math.max(0.3, Math.min(0.9, 300 / Math.max(1, puntos.length)));
            var r = puntos.length > 1500 ? 1 : 1.8;
            puntos.forEach(function (c) {
                g.fillStyle = c[1] < 0.5 ? rojo : acento;
                g.beginPath(); g.arc(x2 + R * c[1] * Math.cos(c[0]), y - R * c[1] * Math.sin(c[0]), r, 0, 2 * Math.PI); g.fill();
            });
            g.globalAlpha = 1;
            g.strokeStyle = '#444'; g.lineWidth = 1.4;
            [x1, x2].forEach(function (x) { g.beginPath(); g.arc(x, y, R, 0, 2 * Math.PI); g.stroke(); });
            g.setLineDash([4, 3]); g.lineWidth = 1.2;
            g.beginPath();                                 // (el triángulo, a la izquierda; su círculo inscrito, a la derecha)
            for (var k = 0; k < 4; k++) { var a = Math.PI / 2 + k * 2 * Math.PI / 3; g[k ? 'lineTo' : 'moveTo'](x1 + R * Math.cos(a), y - R * Math.sin(a)); }
            g.stroke();
            g.beginPath(); g.arc(x2, y, R / 2, 0, 2 * Math.PI); g.stroke();
            g.setLineDash([]);
            Object.keys(pestanas).forEach(function (m) {
                pestanas[m].setAttribute('aria-pressed', m === metodo);
                pestanas[m].style.background = m === metodo ? acento : '';
                pestanas[m].style.color = m === metodo ? '#fff' : '';
            });
            info.innerHTML = 'A la izquierda, las cuerdas; a la derecha, sus puntos medios. En rojo, las largas.<br>' +
                Object.keys(METODOS).filter(function (m) { return datos[m].length; }).map(function (m) {
                    return METODOS[m].nombre + ': <b>' + L.formato(100 * largas(datos[m]) / datos[m].length, 0.1) + ' %</b> de ' + datos[m].length;
                }).join(' · ');
            lienzo.setAttribute('aria-label', todas.length + ' cuerdas, ' + largas(todas) + ' de ellas largas');
        }

        var s = 1047517;                              // (las 60 primeras, siempre las mismas: 20 largas)
        anadir(60, function () { s = (s * 16807) % 2147483647; return s / 2147483647; });
        dibujar();
        if (window.ResizeObserver) {
            var visto = 0;
            new ResizeObserver(function () { if (caja.clientWidth && caja.clientWidth !== visto) { visto = caja.clientWidth; dibujar(); } }).observe(caja);
        }
    });
})();
