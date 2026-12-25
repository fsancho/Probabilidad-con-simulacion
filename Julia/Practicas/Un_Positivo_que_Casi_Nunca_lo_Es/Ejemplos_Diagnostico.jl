#=
Ejemplos_Diagnostico.jl — prácticas del capítulo «Un positivo que casi nunca lo es»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Una moneda sospechosa, pista a pista
  2. Un filtro de correo en veinte líneas
  3. Analizar en grupo
=#

## Preparación
include("../../Librerias/Diagnostico.jl")
using Random, Statistics, Plots
Random.seed!(1)

## 1. Una moneda sospechosa, pista a pista
#=
En una bolsa hay 9 monedas buenas y 1 trucada, que sale cara el 80 % de las veces. Se saca una y se tira muchas veces.
Cada tirada es una pista: la probabilidad de después es la de antes de la siguiente.
=#
function sospecha(trucada, tiradas)
    probabilidad, historia = 0.1, [0.1]
    for _ in 1:tiradas
        cara = rand() < (trucada ? 0.8 : 0.5)
        probabilidad = cara ? bayes(probabilidad, 0.8, 0.5) : bayes(probabilidad, 0.2, 0.5)
        push!(historia, probabilidad)
    end
    return historia
end
figura = plot(; legend = false, xlabel = "tiradas", ylabel = "probabilidad de que sea la trucada", ylims = (0, 1))
for _ in 1:8
    plot!(figura, 0:60, sospecha(true, 60); color = :firebrick, alpha = 0.6)
    plot!(figura, 0:60, sospecha(false, 60); color = :steelblue, alpha = 0.6)
end
figura

## 2. Un filtro de correo en veinte líneas
#=
Cada palabra es una pista. Se cuenta en cuántos correos buenos y malos aparece (con uno de más, para no multiplicar
nunca por cero), y se multiplican las ventajas, como si las palabras fueran independientes. No lo son, y funciona.
=#
malos = ["gana dinero ya", "dinero gratis hoy", "oferta gratis", "gana un premio gratis", "premio de dinero"]
buenos = ["nos vemos hoy", "te mando el informe", "reunion el lunes", "el informe ya esta", "comemos hoy en casa", "gracias por el premio"]
aparece(palabra, correos) = (count(c -> palabra in split(c), correos) + 1) / (length(correos) + 2)
function probabilidad_malo(correo)
    ventaja = length(malos) / length(buenos)
    for palabra in split(correo)
        ventaja *= aparece(palabra, malos) / aparece(palabra, buenos)
    end
    return ventaja / (1 + ventaja)
end
for correo in ("dinero gratis", "el informe hoy", "gana el premio", "comemos el lunes")
    println(rpad(correo, 20), round(probabilidad_malo(correo); digits = 2))
end

## 3. Analizar en grupo
#=
Para buscar una enfermedad que tiene 1 de cada 100 personas se mezclan las muestras de k personas. Si la mezcla da
negativo, basta una prueba para todas; si da positivo, se repite una a una. ¿Qué k ahorra más? (Pruebas sin errores.)
=#
pruebas_por_persona(k; p = 0.01) = (1 + k * prob_grupo_positivo(k, p)) / k
prob_grupo_positivo(k, p) = 1 - (1 - p)^k
grupos = 2:40
println("mejor grupo: ", grupos[argmin(pruebas_por_persona.(grupos))], " personas, con ",
        round(minimum(pruebas_por_persona.(grupos)); digits = 3), " pruebas por persona")
plot(grupos, pruebas_por_persona.(grupos); legend = false, marker = :circle, xlabel = "personas por grupo", ylabel = "pruebas por persona")
