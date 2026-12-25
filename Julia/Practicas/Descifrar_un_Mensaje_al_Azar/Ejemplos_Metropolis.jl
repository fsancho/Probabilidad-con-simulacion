#=
Ejemplos_Metropolis.jl — prácticas del capítulo «Descifrar un mensaje al azar»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Cifra y descifra tu propio texto
  2. Un imán: el modelo de Ising
  3. El viajante: enfriar poco a poco
=#

## Preparación
include("../../Librerias/Metropolis.jl")
using Random, Statistics, Plots
Random.seed!(1)

## 1. Cifra y descifra tu propio texto
# Solo minúsculas sin acentos, sin ñ y sin signos. Cambia el texto por el tuyo.
texto = "cuando salimos de casa todavia era de noche y no se oia nada mas que el viento en los arboles anduvimos una hora " *
        "sin hablar hasta que el camino empezo a subir y alguien dijo que ya se veia el mar desde alli arriba nadie le creyo pero " *
        "seguimos subiendo cada uno pensando en sus cosas y al llegar arriba el sol salia y era verdad"
M = log_transiciones(QUIJOTE)
cifrado = randperm(27)[a_numeros(texto)]
cuenta = parejas(cifrado)
peso(clave) = verosimilitud(cuenta, clave, M)
paseo = metropolis(peso, cambiar_dos, clave_por_frecuencia(cifrado), 15_000)
println(a_texto(cifrado), "\n\n", a_texto(last(paseo)[cifrado]))

## 2. Un imán: el modelo de Ising
#=
Una cuadrícula de imanes que apuntan arriba (+1) o abajo (-1). Cada uno prefiere apuntar como sus vecinos. Un estado
pesa exp(-E/T). Con T alta, desorden; con T baja, se ponen de acuerdo. El cambio es brusco, cerca de T = 2.27.
=#
function iman(n, T, vueltas)
    s = rand((-1, 1), n, n)
    for _ in 1:vueltas*n^2
        i, j = rand(1:n), rand(1:n)
        vecinos = s[mod1(i + 1, n), j] + s[mod1(i - 1, n), j] + s[i, mod1(j + 1, n)] + s[i, mod1(j - 1, n)]
        rand() < exp(-2 * s[i, j] * vecinos / T) && (s[i, j] = -s[i, j])
    end
    return s
end
plot([heatmap(iman(80, T, 300); title = "T = $T", colorbar = false, axis = false, aspect_ratio = 1, c = :grays) for T in (1.8, 2.27, 4.0)]...;
     layout = (1, 3), size = (900, 300))

## 3. El viajante: enfriar poco a poco
# Pasar por 40 ciudades y volver, andando lo menos posible. El cambio: dar la vuelta a un trozo del recorrido.
ciudades = [(rand(), rand()) for _ in 1:40]
distancia(a, b) = hypot(a[1] - b[1], a[2] - b[2])
longitud(ruta) = sum(distancia(ciudades[ruta[i]], ciudades[ruta[mod1(i + 1, 40)]]) for i in 1:40)
dar_la_vuelta(ruta) = (i = rand(1:40); j = rand(i:40); reverse(ruta, i, j))
function enfriar(ruta)
    for T in 0.5 * 0.9 .^ (0:60)
        ruta = last(metropolis(r -> -longitud(r) / T, dar_la_vuelta, ruta, 2000))
    end
    return ruta
end
al_azar = randperm(40)
buena = enfriar(al_azar)
println("al azar: ", round(longitud(al_azar); digits = 2), "   enfriando: ", round(longitud(buena); digits = 2))
cerrada = [buena; buena[1]]
plot([ciudades[c][1] for c in cerrada], [ciudades[c][2] for c in cerrada]; marker = :circle, legend = false, aspect_ratio = 1)
