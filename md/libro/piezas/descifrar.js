/* La pieza «descifrar»: el método de Metropolis lee un mensaje cifrado por sustitución (capítulo «Descifrar un mensaje al azar»).

       :::pieza descifrar

   Se ve el mensaje con la clave de ahora y cómo sube lo verosímil que es. «Empezar a leer» propone cambios de dos letras sin parar.
   La tabla P guarda −10·ln de la frecuencia con la que a cada letra la sigue otra en el comienzo del Quijote (a…z y el espacio).  */
(function () {
    'use strict';
    var P = [94,28,37,28,61,64,47,60,51,54,94,25,35,21,76,49,44,25,22,44,48,51,94,94,52,48,11,10,74,74,74,23,74,74,74,17,67,74,31,74,74,30,74,74,16,74,74,29,74,74,74,74,74,74,16,82,75,82,21,82,82,23,19,82,82,51,82,82,13,82,82,38,82,64,22,82,82,82,82,82,75,19,86,86,86,9,86,86,72,21,86,86,65,59,79,14,86,86,43,79,86,43,62,86,86,86,86,33,49,51,37,39,63,63,42,88,53,45,95,24,43,19,60,58,67,21,20,46,84,47,95,79,63,52,11,17,62,62,62,19,62,62,62,20,62,62,34,62,62,26,62,62,25,62,62,13,62,62,62,62,62,62,14,70,70,70,30,70,70,70,31,70,70,46,63,43,14,70,70,22,70,70,13,70,70,70,70,70,70,8,71,71,71,20,71,71,71,23,71,71,71,71,71,15,71,71,71,71,71,30,71,71,71,71,71,48,20,37,31,29,19,56,33,85,66,29,85,37,36,22,24,57,66,32,30,37,72,48,85,78,85,44,25,15,65,65,65,25,65,65,65,58,65,65,65,65,65,6,65,65,65,65,65,23,65,65,65,65,65,65,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,15,61,51,49,18,60,39,87,30,80,87,21,55,87,20,56,67,87,64,45,43,51,87,87,87,61,16,13,33,79,79,15,79,79,79,19,79,79,79,79,79,17,29,79,79,79,79,24,79,79,79,79,79,72,25,88,31,22,33,53,40,88,32,74,88,63,66,88,19,88,52,58,39,20,45,60,88,88,88,42,12,92,43,38,36,65,62,59,63,61,56,92,36,32,22,85,58,74,24,19,35,92,58,92,92,55,55,8,14,76,76,76,19,76,76,76,29,76,76,35,76,76,12,76,76,24,76,76,23,76,76,76,76,76,76,76,76,76,76,76,76,76,76,76,76,76,76,76,76,76,76,76,76,76,76,0,76,76,76,76,76,76,15,48,41,37,20,80,48,87,25,61,87,42,37,48,18,58,41,38,42,34,48,51,87,87,87,58,17,26,89,40,64,19,61,65,65,26,89,89,69,50,64,29,35,66,89,82,22,27,68,89,89,89,89,9,14,82,75,82,14,82,82,82,25,82,82,82,82,82,14,82,82,20,82,82,31,82,82,82,82,82,71,29,43,36,37,8,69,56,85,25,57,85,39,46,22,63,58,85,31,33,46,85,50,85,85,41,62,28,20,70,70,70,11,70,70,70,12,70,70,70,70,70,21,70,70,70,70,70,25,70,70,70,70,70,59,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,33,35,35,35,35,35,35,35,35,24,35,35,35,35,35,35,21,35,35,35,35,35,35,35,35,35,35,24,29,73,73,73,36,73,73,73,73,73,73,73,73,73,25,73,73,73,73,73,49,73,73,73,73,73,2,9,61,27,61,61,61,47,61,61,61,61,61,61,61,12,54,54,61,61,61,50,61,61,61,61,61,20,24,42,26,22,24,42,47,34,51,56,100,24,29,36,42,27,27,40,26,33,45,35,100,89,29,77,100];
    var ORDEN = ' eaosnrldiutcmpqbyhvgjfzxkw';      // de la más frecuente a la menos
    var A = 'abcdefghijklmnopqrstuvwxyz ';
    var MENSAJE = 'el azar no es la falta de orden sino una clase de orden que no se ve de cerca cuando se mira una sola moneda no se puede decir nada pero ' +
        'cuando se miran muchas aparece una regla que nadie ha puesto y que sin embargo se cumple siempre este libro ha tratado de esa regla de como se ' +
        'descubre jugando y de como se demuestra pensando';
    window.libroPiezas.registrar('descifrar', function (div, p, L) {
        var clave, cuenta, valor, pasos, traza, cifrado, marcha = null, boton = null;
        var verdad = MENSAJE.split('').map(function (l) { return A.indexOf(l); });
        function baraja(u) { var a = A.split('').map(function (_, i) { return i; }); for (var i = 26; i > 0; i--) { var j = Math.floor(u() * (i + 1)), t = a[i]; a[i] = a[j]; a[j] = t; } return a; }
        function porFrecuencia() {
            var veces = new Array(27).fill(0), k = []; cifrado.forEach(function (l) { veces[l]++; });
            veces.map(function (v, i) { return [v, i]; }).sort(function (a, b) { return b[0] - a[0] || a[1] - b[1]; }).forEach(function (q, i) { k[q[1]] = A.indexOf(ORDEN[i]); });
            return k;
        }
        function medir() { var s = 0; cuenta.forEach(function (q) { s -= q[2] * P[27 * clave[q[0]] + clave[q[1]]] / 10; }); return s; }
        function empezar(u) {
            parar();
            var secreta = baraja(u); cifrado = verdad.map(function (l) { return secreta[l]; });
            var t = {}; for (var i = 1; i < cifrado.length; i++) { var k = cifrado[i - 1] * 27 + cifrado[i]; t[k] = (t[k] || 0) + 1; }
            cuenta = Object.keys(t).map(function (k) { return [Math.floor(k / 27), k % 27, t[k]]; });
            clave = porFrecuencia(); valor = medir(); pasos = 0; traza = [valor];
        }
        function andar(n) {
            while (n-- > 0) {
                var i = Math.floor(27 * Math.random()), j = Math.floor(27 * Math.random()), t = clave[i]; clave[i] = clave[j]; clave[j] = t;
                var v = medir();
                if (Math.log(Math.random()) < v - valor) valor = v; else { t = clave[i]; clave[i] = clave[j]; clave[j] = t; }
                pasos++; if (pasos % 25 === 0) traza.push(valor);
            }
        }
        function parar() { if (marcha) clearInterval(marcha); marcha = null; if (boton) boton.textContent = 'Empezar a leer'; }
        var mesa = window.mesaDeAzar(div, {
            alto: function () { return 130; },
            dibujar: function (g, ancho, alto, c) {
                var x0 = 16, W = ancho - 32, H = 92, y0 = 10, min = -1150, max = -660, m = Math.max(80, traza.length);
                g.strokeStyle = '#d5d9de'; g.lineWidth = 1; g.strokeRect(x0, y0, W, H);
                g.strokeStyle = c.acento; g.lineWidth = 1.6; g.beginPath();
                traza.forEach(function (v, i) { var x = x0 + W * i / m, y = y0 + H * (1 - Math.max(0, Math.min(1, (v - min) / (max - min)))); if (i) g.lineTo(x, y); else g.moveTo(x, y); });
                g.stroke(); g.fillStyle = c.acento;
                var fin = traza[traza.length - 1]; g.beginPath(); g.arc(x0 + W * (traza.length - 1) / m, y0 + H * (1 - Math.max(0, Math.min(1, (fin - min) / (max - min)))), 4, 0, 7); g.fill();
                g.fillStyle = c.texto; g.fillText('lo verosímil que es el texto (logaritmo), paso a paso', x0 + W / 2, y0 + H + 14);
            },
            info: function () {
                var bien = 0, texto = cifrado.map(function (l, i) { if (clave[l] === verdad[i]) bien++; return A[clave[l]]; }).join('');
                return '<span style="display:block;text-align:left;font-family:monospace;line-height:1.5;white-space:pre-wrap;overflow-wrap:anywhere;margin:0 1em .6em">' + texto + '</span>' +
                    'Pasos: <b>' + pasos + '</b> · letras en su sitio: <b>' + L.formato(100 * bien / verdad.length, 1) + ' %</b>';
            },
            botones: [['Empezar a leer', function (b) {
                if (marcha) { parar(); return; }
                boton = b && b.nodeType ? b : null; if (boton) boton.textContent = 'Parar';
                marcha = setInterval(function () { if (!document.body.contains(div) || pasos >= 15000) { parar(); return; } andar(25); mesa.dibujar(); }, 50);
            }], ['Otra clave', function () { empezar(Math.random); mesa.dibujar(); }]]
        });
        empezar(window.mesaDeAzar.fijo(27)); mesa.dibujar();
    });
})();
