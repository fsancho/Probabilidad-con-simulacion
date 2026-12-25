#=
Ejemplos_Dados.jl — prácticas del capítulo «La apuesta del caballero de Méré»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. ¿Cuántas partidas necesitaba Méré?
  2. El reparto del bote, simulado
  3. Dados que no son como los demás
  4. Contar o simular
=#

## Preparación
include("../../Librerias/Dados.jl")
using Random, Statistics, Plots
Random.seed!(1)

## 1. ¿Cuántas partidas necesitaba Méré?
# Diez jugadores apuntan sus partidas de la segunda apuesta. ¿Cuándo está claro que es desfavorable?
figura = plot(; ylims = (0.4, 0.6), xscale = :log10, legend = false, xlabel = "partidas", ylabel = "proporción ganada")
for jugador in 1:10
    plot!(figura, 10:20_000, medias_acumuladas(repetir(gana_con_dos_dados, 20_000))[10:end]; alpha = 0.7)
end
hline!(figura, [0.5]; color = :black, linewidth = 2)
figura

## 2. El reparto del bote, simulado
# Se sigue la partida interrumpida muchas veces, y se mira quién gana.
function gana_la_primera(faltan_a, faltan_b)
    while faltan_a > 0 && faltan_b > 0
        rand() < 0.5 ? (faltan_a -= 1) : (faltan_b -= 1)
    end
    return faltan_a == 0
end
for (a, b) in ((1, 1), (1, 2), (1, 3), (2, 3))
    println("le faltan $a y $b: ", mean(repetir(() -> gana_la_primera(a, b), 100_000)))
end

## 3. Dados que no son como los demás
#=
Tres dados con otros números. Cada uno se compara con otro, y gana el mayor. A gana a B casi siempre, y B gana a C…
¿Y quién gana entre A y C?
=#
A, B, C = [2, 2, 4, 4, 9, 9], [1, 1, 6, 6, 8, 8], [3, 3, 5, 5, 7, 7]
gana(x, y) = count(a > b for a in x, b in y) / 36
println("A gana a B: ", gana(A, B), "   B gana a C: ", gana(B, C), "   C gana a A: ", gana(C, A))

## 4. Contar o simular
# La probabilidad de que cuatro dados sumen 14 o más: exacta, contando, y con cada vez más partidas.
exacta = count(t -> sum(t) >= 14, resultados(6, 4)) / 6^4
println("exacta: ", exacta)
for veces in (100, 10_000, 1_000_000)
    println(veces, " partidas: ", mean(repetir(() -> dado() + dado() + dado() + dado() >= 14, veces)))
end
