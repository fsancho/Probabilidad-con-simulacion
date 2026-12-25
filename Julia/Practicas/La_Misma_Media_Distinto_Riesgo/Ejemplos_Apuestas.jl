#=
Ejemplos_Apuestas.jl — prácticas del capítulo «La misma media, distinto riesgo»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. La suma se aleja, la media se acerca
  2. Un mal juego, repartido
  3. Medir muchas veces
  4. Una cartera con sectores
=#

## Preparación
include("../../Librerias/Apuestas.jl")
using Random, Statistics, Plots
Random.seed!(1)

## 1. La suma se aleja, la media se acerca
#=
Una moneda que suma 1 o resta 1. La suma se aparta de 0 cada vez más (como √n); la media, cada vez menos (como 1/√n).
Las líneas discontinuas son dos desviaciones típicas a cada lado.
=#
pasos = 2000
n = 1:pasos
sumas = plot(; title = "la suma", legend = false)
medias = plot(; title = "la media", legend = false, ylims = (-0.5, 0.5))
for _ in 1:15
    camino = cumsum(rand((-1, 1), pasos))
    plot!(sumas, n, camino; alpha = 0.5)
    plot!(medias, n, camino ./ n; alpha = 0.5)
end
plot!(sumas, n, [2 .* sqrt.(n) -2 .* sqrt.(n)]; color = :black, linestyle = :dash)
plot!(medias, n, [2 ./ sqrt.(n) -2 ./ sqrt.(n)]; color = :black, linestyle = :dash)
plot(sumas, medias; layout = (2, 1), size = (700, 600))

## 2. Un mal juego, repartido
# La ruleta: al rojo se acierta con probabilidad 18/37 y se cobra el doble. ¿Con qué frecuencia se sale GANANDO?
for fichas in (1, 10, 100, 1000)
    g = repetir(() -> ganancia_repartida(100, fichas; premio = 2, p = 18 / 37), 20_000)
    println("$fichas fichas: ganas el ", round(100 * mean(g .> 1e-9); digits = 1), " % de las noches; media ",
            round(mean(g); digits = 2), " €")
end

## 3. Medir muchas veces
#=
Un aparato mide una longitud de 20 cm con un error de desviación típica 0.5. ¿Cuántas medidas hay que promediar para que
el error típico de la media baje de 0.1? La ley de la raíz dice que (0.5 / 0.1)^2 = 25.
=#
medir() = 20 + 0.5 * randn()
for medidas in (1, 4, 25, 100)
    promedios = repetir(() -> mean(repetir(medir, medidas)), 5000)
    println("$medidas medidas: error típico ", round(std(promedios); digits = 3))
end

## 4. Una cartera con sectores
#=
Las monedas se agrupan en sectores: las de un mismo sector se copian entre sí, y las de sectores distintos no. ¿Qué
reduce más el riesgo, tener más monedas o tener más sectores? Aquí hay siempre 60 monedas.
=#
ganancia_por_sectores(sectores, por_sector; contagio = 0.7) =
    sum(ganancia_repartida(100 / sectores, por_sector; contagio) for _ in 1:sectores)

for sectores in (1, 2, 5, 10, 30, 60)
    g = repetir(() -> ganancia_por_sectores(sectores, 60 ÷ sectores), 5000)
    println("$sectores sectores de $(60 ÷ sectores): desviación típica ", round(std(g); digits = 1), " €")
end
