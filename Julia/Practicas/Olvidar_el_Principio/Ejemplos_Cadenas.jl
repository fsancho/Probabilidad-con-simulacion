#=
Ejemplos_Cadenas.jl — prácticas del capítulo «Olvidar el principio»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Las pulgas de Ehrenfest
  2. Escribir como quien no sabe escribir
  3. ¿Cuántas veces hay que barajar?
=#

## Preparación
include("../../Librerias/Cadenas.jl")
using Random, Statistics, Plots
Random.seed!(1)

## 1. Las pulgas de Ehrenfest
# 100 pulgas, todas en el mismo perro. Cada vez salta una cualquiera.
function pulgas(N, pasos)
    historia = [N]
    for _ in 1:pasos
        n = historia[end]
        push!(historia, rand(1:N) <= n ? n - 1 : n + 1)
    end
    return historia
end
plot(pulgas(100, 2000); legend = false, xlabel = "saltos", ylabel = "pulgas en el primer perro", ylims = (0, 100))
hline!([50]; color = :firebrick)

## 2. Escribir como quien no sabe escribir
#=
Una cadena de Márkov cuyos estados son grupos de k letras: la siguiente se elige según lo que sigue a ese grupo en un
texto. Con k = 1 no se entiende nada; con k = 3 parece castellano; con k grande, copia.
=#
texto = """en un lugar de la mancha de cuyo nombre no quiero acordarme no ha mucho tiempo que vivia un hidalgo de los de
lanza en astillero adarga antigua rocin flaco y galgo corredor una olla de algo mas vaca que carnero salpicon las mas
noches duelos y quebrantos los sabados lentejas los viernes algun palomino de anadidura los domingos consumian las tres
partes de su hacienda el resto della concluian sayo de velarte calzas de velludo para las fiestas con sus pantuflos de
lo mesmo y los dias de entresemana se honraba con su vellori de lo mas fino tenia en su casa una ama que pasaba de los
cuarenta y una sobrina que no llegaba a los veinte y un mozo de campo y plaza que asi ensillaba el rocin como tomaba la
podadera frisaba la edad de nuestro hidalgo con los cincuenta anos era de complexion recia seco de carnes enjuto de
rostro gran madrugador y amigo de la caza """
letras = collect(replace(texto, '\n' => ' '))
function imitar(letras, k, cuantas)
    sigue = Dict{Vector{Char}, Vector{Char}}()
    circular = [letras; letras[1:k]]
    for i in eachindex(letras)
        push!(get!(sigue, circular[i:i+k-1], Char[]), circular[i+k])
    end
    escrito = letras[1:k]
    for _ in 1:cuantas
        push!(escrito, rand(sigue[escrito[end-k+1:end]]))
    end
    return String(escrito)
end
for k in 1:4
    println(k, ": ", imitar(letras, k, 150), "\n")
end

## 3. ¿Cuántas veces hay que barajar?
#=
Partir la baraja en dos e intercalar. Una baraja nueva es UNA secuencia creciente; tras barajar una vez hay dos
mezcladas, tras dos, cuatro… Se cuentan las secuencias crecientes que quedan y se compara con una baraja al azar.
=#
function intercalar(baraja)
    corte = count(rand(Bool) for _ in baraja)
    a, b = baraja[1:corte], baraja[corte+1:end]
    mezcla = similar(baraja, 0)
    while !isempty(a) || !isempty(b)
        push!(mezcla, popfirst!(rand() < length(a) / (length(a) + length(b)) ? a : b))
    end
    return mezcla
end
secuencias(baraja) = (lugar = invperm(baraja); 1 + count(lugar[k] > lugar[k+1] for k in 1:length(baraja)-1))
al_azar = mean(repetir(() -> secuencias(randperm(52)), 20_000))
println("baraja al azar: ", round(al_azar; digits = 2), " secuencias")
for veces in 1:10
    media = mean(repetir(2000) do
        baraja = collect(1:52)
        for _ in 1:veces
            baraja = intercalar(baraja)
        end
        secuencias(baraja)
    end)
    println(veces, " veces: ", round(media; digits = 2))
end
