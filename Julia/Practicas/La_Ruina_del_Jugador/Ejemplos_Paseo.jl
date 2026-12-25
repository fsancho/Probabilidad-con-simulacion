#=
Ejemplos_Paseo.jl — prácticas del capítulo «La ruina del jugador»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Resolver las ecuaciones sin pensar
  2. Quién va ganando, y durante cuánto tiempo
  3. Pasar la sal
  4. Un paseo por la ciudad
=#

## Preparación
include("../../Librerias/Paseo.jl")
using Random, Statistics, Plots, LinearAlgebra
Random.seed!(1)

## 1. Resolver las ecuaciones sin pensar
#=
h(k) = p·h(k+1) + q·h(k−1) es un sistema de ecuaciones lineales, una por cantidad. El ordenador lo resuelve sin que
haya que encontrar la fórmula, y eso vale también cuando no la hay: aquí, la probabilidad de ganar baja con el dinero.
=#
function resolver(N, p)                             # p(k): probabilidad de ganar con k euros
    A, b = Matrix(1.0I, N - 1, N - 1), zeros(N - 1)
    for k in 1:N-1
        k < N - 1 ? (A[k, k+1] -= p(k)) : (b[k] = p(k))
        k > 1 && (A[k, k-1] -= 1 - p(k))
    end
    return A \ b
end
println("con la ruleta, desde 50: ", resolver(100, k -> 18 / 37)[50], "   fórmula: ", prob_objetivo(50, 100))
plot(resolver(100, k -> 18 / 37); label = "ruleta", xlabel = "dinero", ylabel = "probabilidad de llegar", legend = :topleft)
plot!(resolver(100, k -> 0.55 - 0.001k); label = "favorable con poco, adverso con mucho")

## 2. Quién va ganando, y durante cuánto tiempo
# Dos personas juegan a cara o cruz 1000 veces. ¿Qué parte del tiempo va ganando la primera? No es lo que parece.
function parte_ganando(tiradas)
    diferencia, ganando = 0, 0
    for _ in 1:tiradas
        antes = diferencia
        diferencia += rand((-1, 1))
        ganando += diferencia > 0 || antes > 0
    end
    return ganando / tiradas
end
histogram(repetir(() -> parte_ganando(1000), 20_000); bins = 0:0.05:1, normalize = :pdf, legend = false,
          linecolor = :white, xlabel = "parte del tiempo que la primera va ganando")
plot!(x -> 1 / (π * sqrt(x * (1 - x))), 0.01, 0.99; linewidth = 3, color = :firebrick)    # la ley del arcoseno

## 3. Pasar la sal
function ultima(personas)
    recibida, lugar = falses(personas), 0
    recibida[1] = true
    while true
        lugar = mod(lugar + rand((-1, 1)), personas)
        if !recibida[lugar+1]
            recibida[lugar+1] = true
            all(recibida) && return lugar
        end
    end
end
ultimas = repetir(() -> ultima(10), 50_000)
bar(1:9, [mean(ultimas .== k) for k in 1:9]; legend = false, ylims = (0, 0.2), linecolor = :white,
    xlabel = "distancia, hacia la derecha, a quien empezó", ylabel = "es la última")

## 4. Un paseo por la ciudad
function camino(pasos)
    x, y = [0], [0]
    for _ in 1:pasos
        dx, dy = rand(((1, 0), (-1, 0), (0, 1), (0, -1)))
        push!(x, x[end] + dx)
        push!(y, y[end] + dy)
    end
    return x, y
end
figura = plot(; aspect_ratio = :equal, legend = false, axis = false, grid = false)
for _ in 1:3
    plot!(figura, camino(20_000)...; linewidth = 0.6)
end
scatter!(figura, [0], [0]; color = :black, markersize = 5)
