/* La pieza «album»: un álbum de cromos que el lector completa comprando de uno en uno (capítulo «Completar el álbum»).

       :::pieza album n=50

   Primero se apuesta cuántas compras harán falta; luego se compra (1, 10 o hasta terminar). Arriba, el álbum: un hueco
   por cromo, más oscuro cuanto más repetido. Abajo, una recta con las compras: la apuesta, el álbum en marcha y los ya
   terminados. Empieza con 20 compras hechas, siempre las mismas (es lo que se imprime); lo demás, al azar.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('album', function (div, p, L) {
        var n = Math.max(2, Math.min(100, Math.round(p.n && p.n.numero ? p.n.numero : 50)));
        var veces, compras, distintos, ultimo, terminados = [];
        var tope = Math.ceil(n * (Math.log(n) + 5) / 50) * 50;        // hasta dónde llega la recta (crece si hace falta)

        var apuesta = L.controles(div, {apuesta: {rango: {min: n, max: tope, paso: 1, inicio: 2 * n}}}, ['apuesta'], function () { dibujar(); });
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

        function boton(texto, accion) {
            var b = document.createElement('button');
            b.type = 'button'; b.className = 'pieza-boton'; b.textContent = texto;
            b.addEventListener('click', function () { accion(); dibujar(); });
            botones.append(b);
            return b;
        }
        function vaciar() { veces = new Array(n).fill(0); compras = 0; distintos = 0; ultimo = -1; }
        function comprar(cuantos, azar) {
            for (var i = 0; i < cuantos && distintos < n; i++) {
                var c = Math.floor((azar || Math.random)() * n);
                if (veces[c] === 0) { distintos++; }
                veces[c]++; compras++; ultimo = c;
                if (distintos === n) { terminados.push(compras); }
            }
        }
        var uno = boton('Comprar 1', function () { comprar(1); });
        var diez = boton('Comprar 10', function () { comprar(10); });
        var todo = boton('Terminar el álbum', function () { comprar(Infinity); });
        boton('Otro álbum', vaciar);
        boton('Completar 20 álbumes', function () { for (var i = 0; i < 20; i++) { vaciar(); comprar(Infinity); } });

        function dibujar() {
            var ancho = Math.max(260, Math.round(caja.clientWidth || 600)), M = 14;
            var columnas = ancho < 440 ? 10 : Math.min(25, n), hueco = (ancho - 2 * M) / columnas, filas = Math.ceil(n / columnas);
            var altoAlbum = filas * hueco, alto = Math.round(altoAlbum + 92), dpr = Math.max(2, window.devicePixelRatio || 1);
            lienzo.width = ancho * dpr; lienzo.height = alto * dpr;
            lienzo.style.aspectRatio = ancho + ' / ' + alto;
            var g = lienzo.getContext('2d');
            g.setTransform(dpr, 0, 0, dpr, 0, 0);
            g.clearRect(0, 0, ancho, alto);
            var acento = getComputedStyle(div).getPropertyValue('--acento').trim() || '#1d3a5f', rojo = '#c0392b';
            // el álbum
            g.textAlign = 'center'; g.textBaseline = 'middle';
            g.font = Math.round(Math.min(12, hueco * 0.42)) + 'px system-ui, sans-serif';
            for (var i = 0; i < n; i++) {
                var x = M + (i % columnas) * hueco + 1.5, y = 4 + Math.floor(i / columnas) * hueco + 1.5, l = hueco - 3;
                if (veces[i]) {
                    g.globalAlpha = Math.min(1, 0.3 + 0.14 * (veces[i] - 1));
                    g.fillStyle = acento; g.fillRect(x, y, l, l);
                    g.globalAlpha = 1;
                    g.fillStyle = veces[i] > 2 ? '#fff' : '#222';
                    g.fillText(veces[i], x + l / 2, y + l / 2 + 0.5);
                }
                g.strokeStyle = i === ultimo ? rojo : '#c9ccd2'; g.lineWidth = i === ultimo ? 2 : 1;
                g.strokeRect(x, y, l, l);
            }
            // la recta de las compras
            var max = Math.max(tope, compras, Math.max.apply(null, terminados.concat(0))), base = altoAlbum + 66;
            var X = function (v) { return M + (ancho - 2 * M) * v / max; };
            g.strokeStyle = '#999'; g.lineWidth = 1;
            g.beginPath(); g.moveTo(M, base); g.lineTo(ancho - M, base); g.stroke();
            g.fillStyle = '#666'; g.font = '11px system-ui, sans-serif';
            var salto = max > 1000 ? 500 : max > 400 ? 100 : 50;
            for (var v = 0; v <= max; v += salto) {
                g.beginPath(); g.moveTo(X(v), base); g.lineTo(X(v), base + 4); g.stroke();
                g.fillText(v, X(v), base + 14);
            }
            g.fillStyle = acento;
            var pila = {};
            terminados.forEach(function (c) {
                var casilla = Math.round(X(c) / 7);
                pila[casilla] = (pila[casilla] || 0) + 1;
                g.globalAlpha = 0.55;
                g.beginPath(); g.arc(casilla * 7, base - 5 - Math.min(5, pila[casilla] - 1) * 7, 3, 0, 2 * Math.PI); g.fill();
            });
            g.globalAlpha = 0.25; g.fillRect(X(0), base - 1.5, X(compras) - X(0), 3); g.globalAlpha = 1;
            g.strokeStyle = rojo; g.lineWidth = 1.5; g.setLineDash([4, 3]);
            g.beginPath(); g.moveTo(X(apuesta.apuesta), base - 44); g.lineTo(X(apuesta.apuesta), base); g.stroke(); g.setLineDash([]);
            g.fillStyle = rojo; g.textAlign = X(apuesta.apuesta) > ancho - 70 ? 'right' : 'left';
            g.fillText('tu apuesta', X(apuesta.apuesta) + (g.textAlign === 'left' ? 4 : -4), base - 39);
            // los números
            var lleno = distintos === n;
            uno.disabled = diez.disabled = todo.disabled = lleno;
            var texto = 'Compras: <b>' + compras + '</b> · cromos distintos: <b>' + distintos + '</b> de ' + n +
                        ' · repetidos: <b>' + (compras - distintos) + '</b>';
            if (lleno) { texto += '<br>Álbum completo con ' + compras + ' compras; habías apostado ' + apuesta.apuesta + '.'; }
            if (terminados.length) {
                var media = terminados.reduce(function (a, b) { return a + b; }, 0) / terminados.length;
                texto += '<br>Álbumes completados: ' + terminados.length + ' · media: <b>' + L.formato(media, 0.1) + '</b> compras';
            }
            info.innerHTML = texto;
            lienzo.setAttribute('aria-label', 'Un álbum de ' + n + ' cromos: ' + distintos + ' distintos en ' + compras + ' compras');
        }

        vaciar();
        var s = 7;                                    // (las 20 primeras compras, siempre las mismas)
        comprar(Math.min(20, n), function () { s = (s * 16807) % 2147483647; return s / 2147483647; });
        dibujar();
        if (window.ResizeObserver) {
            var visto = 0;
            new ResizeObserver(function () { if (caja.clientWidth && caja.clientWidth !== visto) { visto = caja.clientWidth; dibujar(); } }).observe(caja);
        }
    });
})();
