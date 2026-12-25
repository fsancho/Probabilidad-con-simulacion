#=
Ejemplos_Llegadas.jl — prácticas del capítulo «El autobús que siempre tarda»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. El azar hace grupos
  2. Por qué los autobuses acaban viniendo por parejas
  3. Dos líneas que sirven
  4. Las clases llenas
  5. Una cola en una ventanilla
=#

## Preparación
include("../../Librerias/Llegadas.jl")
using Random, Statistics, Plots
Random.seed!(1)

## 1. El azar hace grupos
# Una de las dos figuras son puntos al azar; en la otra, los puntos se evitan. ¿Cuál parece «más al azar»?
al_azar = [(rand(), rand()) for _ in 1:400]
se_evitan = [((i + rand()) / 20, (j + rand()) / 20) for i in 0:19 for j in 0:19]
opciones = (; aspect_ratio = :equal, markersize = 2.5, markerstrokewidth = 0, legend = false, axis = false, grid = false)
plot(scatter(al_azar; title = "al azar", opciones...),
     scatter(se_evitan; title = "uno por casilla", opciones...); size = (800, 400))

## 2. Por qué los autobuses acaban viniendo por parejas
#=
Una línea circular con 6 autobuses, que salen repartidos por igual. En cada vuelta, un autobús tarda un poco más cuanta
más gente recoge, y recoge a más gente cuanto más lejos va del anterior. El que se retrasa, se retrasa más: los huecos
se vuelven desiguales solos.
=#
function huecos_tras(vueltas; autobuses = 6, contagio = 0.12, ruido = 0.3)
    huecos = fill(10.0, autobuses)
    for _ in 1:vueltas
        retrasos = contagio .* (huecos .- 10) .+ ruido .* randn(autobuses)
        nuevos = huecos .+ retrasos .- circshift(retrasos, 1)
        huecos = max.(nuevos, 0.1)
        huecos .*= 10autobuses / sum(huecos)
    end
    return huecos
end
espera_media(huecos) = sum(abs2, huecos) / (2sum(huecos))
for vueltas in (0, 5, 10, 20, 40)
    println(vueltas, " vueltas: se esperan ", round(mean(repetir(() -> espera_media(huecos_tras(vueltas)), 2000)); digits = 1), " min")
end

## 3. Dos líneas que sirven
# Una pasa cada 10 minutos y la otra cada 15. Los ritmos se suman: 1/10 + 1/15 = 1/6.
primera, segunda = llegadas_con_huecos(() -> exponencial(10), 30_000), llegadas_con_huecos(() -> exponencial(15), 20_000)
fin = min(primera[end], segunda[end])
println("espera media: ", mean(repetir(100_000) do
    t = 0.99fin * rand()
    min(espera(primera, t), espera(segunda, t))
end))

## 4. Las clases llenas
clases = [10, 15, 20, 25, 30, 180, 220]
println("según la universidad: ", mean(clases))
estudiantes = reduce(vcat, [fill(c, c) for c in clases])       # cada estudiante dice el tamaño de su clase
println("según los estudiantes: ", mean(estudiantes))
println("con la fórmula:        ", mean(clases) + var(clases; corrected = false) / mean(clases))

## 5. Una cola en una ventanilla
#=
Llegan clientes al azar, uno cada 10 minutos, y atenderlos cuesta un tiempo exponencial. Lo que espera cada uno sale
de lo que esperó el anterior. Al acercarse el ritmo de llegada al de atención, la cola se dispara.
=#
function espera_en_cola(atencion_media; clientes = 50_000)
    en_cola, total = 0.0, 0.0
    for _ in 1:clientes
        total += en_cola
        en_cola = max(0.0, en_cola + exponencial(atencion_media) - exponencial(10))
    end
    return total / clientes
end
atenciones = 1:0.5:9
plot(atenciones, espera_en_cola.(atenciones); marker = :circle, legend = false,
     xlabel = "minutos para atender a cada cliente", ylabel = "minutos de cola, de media")
