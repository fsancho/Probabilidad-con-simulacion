#=
Ejemplos_Campana.jl — prácticas del capítulo «La campana aparece sola»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. La nube redonda
  2. Cambiar los sumandos de uno en uno
  3. El aparato de Galton
  4. Máximos: otra curva universal
=#

## Preparación
include("../../Librerias/Campana.jl")
using Random, Statistics, Plots
Random.seed!(1)

## 1. La nube redonda
# Dos coordenadas independientes. Con uniformes, la nube es un cuadrado; con exponenciales con signo, un rombo; con normales, un círculo.
con_signo() = rand((-1, 1)) * -log(1 - rand())
opciones = (; aspect_ratio = :equal, markersize = 1.3, markerstrokewidth = 0, legend = false, alpha = 0.5)
nube(azar) = (repetir(azar, 6000), repetir(azar, 6000))
plot(scatter(nube(() -> 2rand() - 1)...; title = "uniformes", opciones...),
     scatter(nube(con_signo)...; title = "exponenciales", opciones...),
     scatter(nube(randn)...; title = "normales", opciones...); layout = (1, 3), size = (900, 320))

## 2. Cambiar los sumandos de uno en uno
#=
La demostración de Lindeberg, en marcha: 10 sumandos, de los que k ya son normales. Se mira cuánto cambia la proporción
de sumas menores que −1 al ir cambiándolos.
=#
hibrida(k, n) = (sum((dado_raro() - 1.9) / sqrt(2.69) for _ in 1:n-k; init = 0.0) + sum(randn() for _ in 1:k; init = 0.0)) / sqrt(n)
for k in 0:2:10
    println(k, " cambiados: ", mean(repetir(() -> hibrida(k, 10) < -1, 200_000)))
end
println("la campana:  ", prob_normal(-Inf, -1))

## 3. El aparato de Galton
# Cada bola tropieza con 12 filas de clavos, y en cada uno va a la izquierda o a la derecha.
bola() = count(rand(Bool) for _ in 1:12)
bolas = repetir(bola, 5000)
bar(0:12, [count(==(k), bolas) for k in 0:12]; legend = false, linecolor = :white, xlabel = "casilla")
plot!(x -> 5000campana((x - 6) / sqrt(3)) / sqrt(3), 0, 12; linewidth = 3, color = :firebrick)

## 4. Máximos: otra curva universal
#=
Si en lugar de sumar muchos valores nos quedamos con el MAYOR, también aparece una forma que no depende de los detalles.
No es la campana: es asimétrica. Es la que tenía el álbum, que termina cuando llega el último cromo.
=#
mayor_espera(n) = maximum(repetir(() -> -log(1 - rand()), n)) - log(n)
histogram(repetir(() -> mayor_espera(1000), 20_000); bins = -3:0.2:8, normalize = :pdf, linecolor = :white, legend = false)
plot!(x -> exp(-x - exp(-x)), -3, 8; linewidth = 3, color = :firebrick)
