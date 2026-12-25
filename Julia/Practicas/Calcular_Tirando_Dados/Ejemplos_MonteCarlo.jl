#=
Ejemplos_MonteCarlo.jl — prácticas del capítulo «Calcular tirando dados»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Neutrones contra un muro
  2. Puntos que se reparten mejor que al azar
  3. Elegir la g: buscar la mejor campana
=#

## Preparación
include("../../Librerias/MonteCarlo.jl")
using Random, Statistics, Plots
Random.seed!(1)

## 1. Neutrones contra un muro
#=
Un neutrón entra en un muro. Recorre una distancia exponencial de media 1 y choca: con probabilidad 0.3 se absorbe, y
si no, sale en una dirección cualquiera. ¿Qué parte atraviesa el muro, según su grosor?
=#
function atraviesa(grosor)
    x, direccion = 0.0, 1.0                  # direccion: cuánto avanza hacia el otro lado por unidad recorrida
    while true
        x += direccion * randexp()
        x >= grosor && return true
        x < 0 && return false
        rand() < 0.3 && return false
        direccion = 2rand() - 1
    end
end
grosores = 0:0.5:8
pasan = [mean(repetir(() -> atraviesa(g), 200_000)) for g in grosores]
plot(grosores, max.(pasan, 1e-6); yscale = :log10, marker = :circle, legend = false, xlabel = "grosor del muro", ylabel = "proporción que atraviesa")

## 2. Puntos que se reparten mejor que al azar
#=
Los puntos al azar dejan huecos y grumos. Hay sucesiones pensadas para no dejarlos: la de Halton escribe 1, 2, 3… en
base 2, 3, 5… y les da la vuelta a las cifras.
=#
function halton(i, base)
    x, peso = 0.0, 1 / base
    while i > 0
        x += peso * (i % base)
        i, peso = i ÷ base, peso / base
    end
    return x
end
scatter([halton(i, 2) for i in 1:500], [halton(i, 3) for i in 1:500]; legend = false, aspect_ratio = 1, markersize = 2)

##
f(x) = prod(1 + (t - 0.5) / 2 for t in x)       # su integral en el cubo unidad es 1, en cualquier dimensión
for n in (100, 1000, 10_000, 100_000)
    primos = (2, 3, 5, 7, 11)
    repartidos = mean(f(ntuple(j -> halton(i, primos[j]), 5)) for i in 1:n)
    al_azar = sqrt(mean((mean(f(rand(5)) for _ in 1:n) - 1)^2 for _ in 1:20))
    println(n, " puntos en dimensión 5:  Halton se equivoca en ", round(abs(repartidos - 1); sigdigits = 2), ";  el azar, en ", round(al_azar; sigdigits = 2))
end

## 3. Elegir la g: buscar la mejor campana
# El error del volumen de la bola en dimensión 10, según la anchura de la campana con la que se echan los puntos.
function error_con_anchura(s)
    peso() = (x = s * randn(10); en_la_bola(x) * (2π * s^2)^5 * exp(sum(abs2, x) / (2s^2)))
    return con_error(repetir(peso, 100_000)).error
end
anchuras = 0.15:0.025:0.6
plot(anchuras, error_con_anchura.(anchuras); marker = :circle, legend = false, yscale = :log10, xlabel = "anchura de la campana", ylabel = "error típico")
println("la mejor: ", argmin(error_con_anchura, anchuras), "   (1/√10 = ", 1 / sqrt(10), ")")
