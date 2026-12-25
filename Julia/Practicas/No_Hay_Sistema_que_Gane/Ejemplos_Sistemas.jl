#=
Ejemplos_Sistemas.jl — prácticas del capítulo «No hay sistema que gane»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Inventa tu propio sistema
  2. El juego de Penney: elegir después es mejor
  3. La urna de Pólya
=#

## Preparación
include("../../Librerias/Sistemas.jl")
using Random, Statistics, Plots
Random.seed!(1)

## 1. Inventa tu propio sistema
# Recibe el dinero y los fallos seguidos, y devuelve la apuesta. Cambia lo que quieras: el cociente no se moverá.
mi_sistema(dinero, perdidas) = dinero > 1050 ? 0.0 : perdidas == 0 ? 5.0 : 5.0 + 10.0 * perdidas
noches = repetir(() -> una_noche(mi_sistema, 1000, 100), 400_000)
println("noches buenas: ", mean(n.dinero > 1000 for n in noches))
println("ganancia / apostado: ", (mean(n.dinero for n in noches) - 1000) / mean(n.apostado for n in noches), "   (−1/37 = ", -1 / 37, ")")

## 2. El juego de Penney: elegir después es mejor
#=
Tú eliges un patrón de tres tiradas y yo, después, otro. Gana el que salga antes. Para cada patrón tuyo hay uno mío
que gana más de la mitad de las veces: no existe «el mejor patrón», como en piedra, papel o tijera.
=#
function sale_antes(a, b)
    tiradas = join(rand(('C', 'X'), 3))
    while tiradas != a && tiradas != b
        tiradas = tiradas[2:3] * rand(('C', 'X'))
    end
    return tiradas == a
end
patrones = [join(t) for t in Iterators.product("CX", "CX", "CX")][:]
for tuyo in patrones
    mio = argmax(m -> m == tuyo ? 0.0 : mean(repetir(() -> sale_antes(m, tuyo), 4000)), patrones)
    println("si eliges ", tuyo, ", elijo ", mio, " y gano con probabilidad ", round(mean(repetir(() -> sale_antes(mio, tuyo), 20_000)); digits = 2))
end

## 3. La urna de Pólya
# La proporción de rojas es una martingala: de media no cambia. Cada urna se asienta, pero cada una en un valor distinto.
function urna(pasos)
    rojas, historia = 1, [0.5]
    for n in 2:pasos+1
        rojas += rand() < rojas / n
        push!(historia, rojas / (n + 1))
    end
    return historia
end
plot([urna(1000) for _ in 1:12]; legend = false, xlabel = "pasos", ylabel = "proporción de rojas", ylims = (0, 1))

## ¿Dónde se asientan? Todos los valores son igual de probables.
finales = repetir(() -> urna(1000)[end], 5000)
println("media: ", mean(finales))
histogram(finales; bins = 20, normalize = :pdf, legend = false, linecolor = :white)
