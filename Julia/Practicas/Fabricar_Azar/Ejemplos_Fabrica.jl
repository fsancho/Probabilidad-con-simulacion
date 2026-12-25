#=
Ejemplos_Fabrica.jl — prácticas del capítulo «Fabricar azar»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Adivinar el número siguiente
  2. Una batería de pruebas para tu generador
  3. Rechazo en muchas dimensiones: cuando deja de servir
=#

## Preparación
include("../../Librerias/Fabrica.jl")
using Random, Statistics, Plots
Random.seed!(1)

## 1. Adivinar el número siguiente
# Quien conoce el generador y ve UN valor, sabe todos los que vienen.
secreto = congruencial(rand(1:10^9))
visto = secreto()
espia = congruencial(round(Int, visto * (2^31 - 1)))
println("el siguiente será ", espia(), "   y es ", secreto())

## 2. Una batería de pruebas para tu generador
#=
Tres pruebas con respuesta conocida. Cada una mira algo distinto: el reparto, las parejas seguidas y los planos.
Un valor cercano a 0 es bueno; mucho mayor que 0.01, sospechoso.
=#
function pruebas(azar; n = 60_000)
    u = repetir(azar, n)
    reparto = maximum(abs(mean(u .<= x) - x) for x in 0:0.01:1)
    parejas = abs(cor(u[1:end-1], u[2:end]))
    entero(x) = abs(x - round(x)) < 0.1
    planos = abs(mean(entero(9u[i] - 6u[i+1] + u[i+2]) for i in 1:3:n-2) - 0.2)
    return map(x -> round(x; digits = 4), (reparto = reparto, parejas = parejas, planos = planos))
end
println("Julia:         ", pruebas(rand))
println("16807:         ", pruebas(congruencial(1)))
println("RANDU:         ", pruebas(congruencial(1; a = 65539, m = 2^31)))
println("a = 5, m = 2^20: ", pruebas(congruencial(1; a = 5, c = 1, m = 2^20)))

## 3. Rechazo en muchas dimensiones: cuando deja de servir
#=
Para elegir un punto en una bola, se lanza a un cubo y se descarta si cae fuera. En dos dimensiones se acierta el 79 %
de las veces. ¿Y en diez? El capítulo «Calcular tirando dados» empieza aquí.
=#
for d in (2, 4, 6, 8, 10)
    aciertos = mean(repetir(() -> sum(abs2, 2 .* rand(d) .- 1) <= 1, 400_000))
    println("dimensión ", d, ": se acepta el ", round(100aciertos; digits = 3), " %")
end
