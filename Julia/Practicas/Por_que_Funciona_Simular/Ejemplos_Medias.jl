#=
Ejemplos_Medias.jl — prácticas del capítulo «Por qué funciona simular»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Entrar en la banda y quedarse
  2. La media de muchos faros es un faro
  3. ¿Quién manda en la suma?
  4. La apuesta de San Petersburgo
=#

## Preparación
include("../../Librerias/Medias.jl")
using Random, Statistics, Plots
Random.seed!(1)

## 1. Entrar en la banda y quedarse
# La ley fuerte: de 300 series de monedas, ¿cuántas vuelven a salir de la banda DESPUÉS de cada momento?
medias = caminos(() -> rand((1, -1)), 20_000, 300)
for desde in (100, 1000, 5000, 10_000)
    ahora = mean(abs.(medias[desde, :]) .> 0.05)
    alguna_vez = mean(maximum(abs, medias[desde:end, :]; dims = 1) .> 0.05)
    println("desde ", desde, ": fuera en ese momento, ", ahora, "; fuera alguna vez después, ", alguna_vez)
end

## 2. La media de muchos faros es un faro
uno = repetir(cauchy, 50_000)
media_de_100 = repetir(() -> mean(repetir(cauchy, 100)), 50_000)
opciones = (; bins = -6:0.25:6, normalize = :pdf, linecolor = :white, legend = false)
plot(histogram(filter(x -> abs(x) < 6, uno); title = "un faro", opciones...),
     histogram(filter(x -> abs(x) < 6, media_de_100); title = "media de 100", opciones...); size = (750, 300))

## 3. ¿Quién manda en la suma?
# Qué parte de la suma de los valores absolutos se debe al mayor de todos.
parte_del_mayor(experimento, n) = (v = abs.(repetir(experimento, n)); maximum(v) / sum(v))
for n in (10, 100, 1000, 10_000)
    println(n, ": dado ", round(median(repetir(() -> parte_del_mayor(() -> rand(1:6), n), 200)); digits = 4),
            "   faro ", round(median(repetir(() -> parte_del_mayor(cauchy, n), 200)); digits = 4))
end

## 4. La apuesta de San Petersburgo
function petersburgo()
    premio = 2.0
    while rand(Bool)
        premio *= 2
    end
    return premio
end
figura = plot(; xscale = :log10, yscale = :log10, legend = false, xlabel = "partidas", ylabel = "ganancia media")
for _ in 1:6
    plot!(figura, 1:50_000, medias_acumuladas(repetir(petersburgo, 50_000)))
end
plot!(figura, n -> max(1, log2(n)), 2, 50_000; color = :black, linestyle = :dash)     # crece como el logaritmo de n
