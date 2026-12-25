#=
Ejemplos_Encuestas.jl — prácticas del capítulo «Preguntar a mil para saber de millones»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Preguntar por barrios
  2. El número de serie más alto
  3. Un margen sin fórmulas: remuestrear
  4. Parar cuando conviene
=#

## Preparación
include("../../Librerias/Encuestas.jl")
using Random, Statistics, Plots
Random.seed!(1)

## 1. Preguntar por barrios
#=
Tres barrios del mismo tamaño, con apoyos muy distintos. En lugar de preguntar a 900 personas de toda la ciudad, se
pregunta a 300 de cada barrio. La media es la misma, y el error, menor: el azar ya no decide cuántas son de cada barrio.
=#
barrios = (0.1, 0.5, 0.9)
de_toda_la_ciudad() = encuesta(mean(barrios), 900)
por_barrios() = mean(encuesta(p, 300) for p in barrios)
println("de toda la ciudad: ", std(repetir(de_toda_la_ciudad, 20_000)))
println("por barrios:       ", std(repetir(por_barrios, 20_000)))

## 2. El número de serie más alto
# Se capturan 5 máquinas numeradas del 1 al 300. ¿Cuántas hay?
capturar(N, k) = randperm(N)[1:k]
estimadores = ("el mayor" => v -> maximum(v),
               "el doble de la media" => v -> 2mean(v) - 1,
               "el mayor, corregido" => v -> maximum(v) * (1 + 1 / length(v)) - 1)
for (nombre, estimar) in estimadores
    e = repetir(() -> estimar(capturar(300, 5)), 20_000)
    println(rpad(nombre, 24), "media ", round(mean(e); digits = 1), "   error típico ", round(sqrt(mean((e .- 300) .^ 2)); digits = 1))
end

## 3. Un margen sin fórmulas: remuestrear
#=
¿Y si lo que se estima es una MEDIANA, para la que no tenemos fórmula? Se toma la muestra como si fuera la población, se
sacan de ella muchas muestras (con repetición) y se mira cuánto varía la mediana.
=#
muestra = repetir(() -> exp(randn()), 200)                 # unos ingresos, en miles de euros
medianas = repetir(() -> median(rand(muestra, 200)), 5000)
println("mediana observada: ", round(median(muestra); digits = 2), "; intervalo: ", round.(quantile(medianas, (0.025, 0.975)); digits = 2))
nuevas = repetir(() -> median(repetir(() -> exp(randn()), 200)), 5000)
println("lo que varía de verdad: ", round.(quantile(nuevas, (0.025, 0.975)); digits = 2))

## 4. Parar cuando conviene
#=
Una trampa: preguntar de 100 en 100 y parar en cuanto el intervalo deje fuera el 50 %. Con una moneda equilibrada, cada
intervalo falla 5 veces de cada 100. ¿Y mirando 30 veces?
=#
function alguna_vez_fuera(miradas)
    favorables = 0
    for k in 1:miradas
        favorables += count(rand() < 0.5 for _ in 1:100)
        desde, hasta = intervalo_confianza(favorables / 100k, 100k)
        desde <= 0.5 <= hasta || return true
    end
    return false
end
for miradas in (1, 5, 30)
    println(miradas, " miradas: se «descubre» algo el ", round(100mean(repetir(() -> alguna_vez_fuera(miradas), 5000)); digits = 1), " % de las veces")
end
