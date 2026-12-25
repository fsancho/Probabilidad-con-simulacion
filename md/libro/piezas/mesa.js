/* La MESA común de las piezas de azar de este códice: el lienzo que se adapta al ancho, la línea de datos y los botones.
   No es una pieza: la usan las demás (va la primera en [web] scripts de libro.toml).

       var mesa = window.mesaDeAzar(div, {
           alto: function (ancho) { return 200; },            // el alto del lienzo, según el ancho
           dibujar: function (g, ancho, alto, tinta) { … },   // en píxeles; tinta: acento, rojo, gris, texto
           info: function () { return 'HTML'; },              // lo que dice debajo
           botones: [['Texto', function () { … }], …]         // tras cada uno se vuelve a dibujar
       });
       mesa.dibujar();                                        // volver a dibujar
       mesaDeAzar.fijo(7)                                     // un azar que siempre da lo mismo (para empezar)  */
(function () {
    'use strict';
    window.mesaDeAzar = function (div, o) {
        var caja = document.createElement('div'), lienzo = document.createElement('canvas');
        caja.className = 'pieza-grafica';
        lienzo.style.cursor = 'default';
        lienzo.setAttribute('role', 'img');
        caja.append(lienzo);
        var info = document.createElement('div'), fila = document.createElement('div');
        info.className = 'pieza-leyenda pieza-grafo-info';
        fila.className = 'pieza-controles';
        div.append(caja, info, fila);
        function dibujar() {
            var ancho = Math.max(260, Math.round(caja.clientWidth || 600)), alto = Math.round(o.alto(ancho));
            var dpr = Math.max(2, window.devicePixelRatio || 1);
            lienzo.width = ancho * dpr; lienzo.height = alto * dpr;
            lienzo.style.aspectRatio = ancho + ' / ' + alto;
            var g = lienzo.getContext('2d');
            g.setTransform(dpr, 0, 0, dpr, 0, 0);
            g.clearRect(0, 0, ancho, alto);
            g.font = '11px system-ui, sans-serif'; g.textAlign = 'center'; g.textBaseline = 'middle';
            o.dibujar(g, ancho, alto, {
                acento: getComputedStyle(div).getPropertyValue('--acento').trim() || '#1d3a5f',
                rojo: '#c0392b', gris: '#d5d8dd', texto: '#555'
            });
            info.innerHTML = o.info();
            lienzo.setAttribute('aria-label', info.textContent);
        }
        (o.botones || []).forEach(function (x) {
            var b = document.createElement('button');
            b.type = 'button'; b.className = 'pieza-boton'; b.textContent = x[0];
            b.addEventListener('click', function () { x[1](b); dibujar(); });
            fila.append(b);
        });
        if (window.ResizeObserver) {
            var visto = 0;
            new ResizeObserver(function () { if (caja.clientWidth && caja.clientWidth !== visto) { visto = caja.clientWidth; dibujar(); } }).observe(caja);
        }
        return {dibujar: dibujar, lienzo: lienzo, info: info};
    };
    window.mesaDeAzar.fijo = function (s) {
        return function () { s = (s * 16807) % 2147483647; return s / 2147483647; };
    };
})();
