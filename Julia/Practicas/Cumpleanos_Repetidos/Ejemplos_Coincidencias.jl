#=
Ejemplos_Coincidencias.jl — prácticas del capítulo «Cumpleaños repetidos»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. ¿Quién provoca la primera coincidencia?
  2. Cuántas parejas coinciden
  3. Tres personas el mismo día
  4. Un mundo de tamaño desconocido
=#

## Preparación
include("../../Librerias/Coincidencias.jl")
using Random, Statistics, Plots
Random.seed!(1)

## 1. ¿Quién provoca la primera coincidencia?
# Se regala una entrada a la primera persona de la cola que coincida con alguna anterior. ¿Qué puesto conviene?
puestos = repetir(personas_hasta_repetir, 200_000)
println("puesto medio: ", mean(puestos))
exacta(n) = prob_coincidencia(n) - prob_coincidencia(n - 1)
println("mejor puesto: ", argmax(exacta.(1:80)))
histogram(puestos; bins = 0.5:1:80.5, normalize = :pdf, legend = false, linecolor = :white, xlabel = "puesto en la cola")
plot!(1:80, exacta.(1:80); linewidth = 2, color = :firebrick)

## 2. Cuántas parejas coinciden
# Con 23 personas se espera menos de una pareja (253/365 = 0.69), y sin embargo hay alguna la mitad de las veces.
parejas = repetir(() -> parejas_iguales(fechas(23)), 200_000)
println("media de parejas: ", mean(parejas), "   (253/365 = ", 253 / 365, ")")
for k in 0:4
    println(k, " parejas: ", mean(parejas .== k), "   Poisson: ", exp(-253 / 365) * (253 / 365)^k / factorial(k))
end

## 3. Tres personas el mismo día
hay_trio(lista) = any(count(==(d), lista) >= 3 for d in unique(lista))
for n in (60, 80, 88, 100)
    println(n, " personas: ", mean(repetir(() -> hay_trio(fechas(n)), 20_000)))
end

## 4. Un mundo de tamaño desconocido
# Estimar el número de peces de un lago por los avistamientos repetidos: ¿cuánto mejora con más avistamientos?
function estimar(avistamientos; peces = 2000)
    r = parejas_iguales(fechas(avistamientos; dias = peces))
    return r == 0 ? NaN : avistamientos * (avistamientos - 1) / 2r
end
for n in (100, 300, 1000)
    e = filter(!isnan, repetir(() -> estimar(n), 300))
    println(n, " avistamientos: la mitad de los estudios dan entre ", round(Int, quantile(e, 0.25)), " y ", round(Int, quantile(e, 0.75)))
end
