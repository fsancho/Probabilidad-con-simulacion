#=
Ejemplos_AzarGeometrico.jl — prácticas del capítulo «Elegir una cuerda al azar»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Dibujar las cuerdas
  2. Elegir un punto del círculo (y cómo no hacerlo)
  3. La suma de dos uniformes
  4. El palo roto, de dos maneras
  5. Las agujas, dibujadas
=#

## Preparación
include("../../Librerias/AzarGeometrico.jl")
using Random, Statistics, Plots
Random.seed!(1)

## 1. Dibujar las cuerdas
function dibujar_cuerdas(elegir_cuerda, cuantas; titulo = "")
    figura = plot(; aspect_ratio = :equal, axis = false, grid = false, legend = false, title = titulo, titlefontsize = 9)
    for cuerda in repetir(elegir_cuerda, cuantas)
        (x1, y1), (x2, y2) = cuerda
        plot!(figura, [x1, x2], [y1, y2]; alpha = 0.3, color = es_larga(cuerda) ? :firebrick : :steelblue)
    end
    return figura
end
plot(dibujar_cuerdas(cuerda_por_extremos, 300; titulo = "dos puntos del borde"),
     dibujar_cuerdas(cuerda_por_radio, 300; titulo = "un punto de un radio"),
     dibujar_cuerdas(cuerda_por_centro, 300; titulo = "un punto medio"); layout = (1, 3), size = (900, 320))

## 2. Elegir un punto del círculo (y cómo no hacerlo)
#=
Con el ángulo y el radio uniformes, los puntos se amontonan en el centro: es la paradoja de Bertrand otra vez. Para que
se repartan por igual en ÁREA, el radio tiene que ser la raíz de un uniforme: es el cambio de variable, al revés.
=#
mal() = (r = rand(); a = 2π * rand(); (r * cos(a), r * sin(a)))
bien() = (r = sqrt(rand()); a = 2π * rand(); (r * cos(a), r * sin(a)))
opciones = (; aspect_ratio = :equal, markersize = 1.5, markerstrokewidth = 0, legend = false)
plot(scatter(repetir(mal, 4000); title = "radio uniforme", opciones...),
     scatter(repetir(bien, 4000); title = "raíz de un uniforme", opciones...); size = (800, 400))

## 3. La suma de dos uniformes
# Cada sumando es plano; la suma, no: hay muchas más maneras de sumar 1 que de sumar 0 o 2. ¿Y con tres? ¿Y con doce?
figuras = [histogram(repetir(() -> sum(rand(k)), 50_000); normalize = :pdf, legend = false, linecolor = :white,
                     title = "suma de $k") for k in (1, 2, 3, 12)]
plot(figuras...; layout = (2, 2))

## 4. El palo roto, de dos maneras
# Hay triángulo si ningún trozo mide más de la mitad.
forma_triangulo(trozos) = maximum(trozos) < 1 / 2

function dos_cortes()                         # dos puntos a la vez
    a, b = minmax(rand(), rand())
    return (a, b - a, 1 - b)
end
function corte_y_corte()                      # un corte, y luego otro en uno de los dos trozos
    a = rand()
    elegido, otro = rand() < 0.5 ? (a, 1 - a) : (1 - a, a)
    corte = elegido * rand()
    return (corte, elegido - corte, otro)
end
println("dos cortes a la vez: ", mean(forma_triangulo.(repetir(dos_cortes, 200_000))))
println("un corte y luego otro: ", mean(forma_triangulo.(repetir(corte_y_corte, 200_000))))

## 5. Las agujas, dibujadas
figura = plot(; aspect_ratio = :equal, legend = false, grid = false, title = "en rojo, las que cruzan")
hline!(figura, 0:6; color = :gray)
for _ in 1:150
    x, y, angulo = 9rand(), 6rand(), π * rand()
    dx, dy = cos(angulo) / 2, sin(angulo) / 2
    cruza = floor(y - dy) != floor(y + dy)
    plot!(figura, [x - dx, x + dx], [y - dy, y + dy]; color = cruza ? :firebrick : :steelblue, linewidth = 1.5)
end
figura
