#=
Ejemplos_Album.jl — prácticas del capítulo «Completar el álbum»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Un álbum, paso a paso
  2. ¿Cuánto se aparta un álbum de la media?
  3. Sobres de cinco cromos distintos
  4. Varios cromos raros
=#

## Preparación
include("../../Librerias/Album.jl")
using Random, Statistics, Plots
Random.seed!(1)

## 1. Un álbum, paso a paso
# Las llegadas dicen en qué compra apareció cada cromo nuevo; las esperas, cuánto costó cada uno.
llegadas = completar_album(10)
esperas(llegadas)

# La suma de las esperas es el total: es la primera línea de la demostración.
sum(esperas(llegadas)) == last(llegadas)

## 2. ¿Cuánto se aparta un álbum de la media?
totales = repetir(() -> compras_album(50), 10_000)
esperadas = compras_esperadas(50)

# ¿Qué parte de los álbumes se completa antes de la media? No es la mitad: unos pocos muy largos la empujan hacia arriba.
println("Hasta la media:         ", mean(totales .<= esperadas))
println("Más de 300 compras:     ", mean(totales .> 300))
println("La mitad acaba antes de ", median(totales))

## 3. Sobres de cinco cromos distintos
#=
Un sobre trae `por_sobre` cromos distintos entre sí. Contamos los CROMOS comprados, para comparar con los sueltos.
=#
function cromos_con_sobres(n, por_sobre)
    tengo = falses(n)
    sobres = 0
    while !all(tengo)
        sobres += 1
        tengo[randperm(n)[1:por_sobre]] .= true
    end
    return sobres * por_sobre
end

for por_sobre in (1, 5, 10, 25)
    media = mean(repetir(() -> cromos_con_sobres(50, por_sobre), 3000))
    println("sobres de $por_sobre: ", round(media; digits = 1), " cromos")
end

## 4. Varios cromos raros
# ¿Cómo crece el coste con el número de cromos raros (diez veces menos frecuentes)?
raros = 0:2:10
costes = map(raros) do r
    pesos = [fill(0.1, r); ones(50 - r)]
    mean(repetir(() -> compras_album(50; probabilidades = pesos / sum(pesos)), 1000))
end
plot(raros, costes; marker = :circle, legend = false, xlabel = "cromos raros", ylabel = "compras, de media")
