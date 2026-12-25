#============================================================================

Simular.jl — repetir un experimento al azar y mirar qué sale

Todo el libro usa la misma idea: un EXPERIMENTO es una función sin argumentos
que, cada vez que se llama, hace algo al azar y devuelve un resultado. Lo demás
es repetirlo muchas veces.

    dado() = rand(1:6)
    repetir(dado, 1000)            # 1000 tiradas
    medias_acumuladas(repetir(dado, 1000))

============================================================================#

"""
    repetir(experimento, veces) -> Vector

Los resultados de hacer `veces` veces el `experimento` (una función sin
argumentos).
"""
repetir(experimento, veces) = [experimento() for _ in 1:veces]

"""
    medias_acumuladas(resultados) -> Vector{Float64}

La media de los primeros 1, 2, 3… resultados: para ver cómo se va asentando.
"""
function medias_acumuladas(resultados)
    medias = Float64[]
    suma = 0.0
    for (k, resultado) in enumerate(resultados)
        suma += resultado
        push!(medias, suma / k)
    end
    return medias
end

"""
    elegir(probabilidades) -> Int

Elige al azar una posición: la `i` sale con probabilidad `probabilidades[i]`
(que deben sumar 1). Se tira un número entre 0 y 1 y se mira en qué tramo cae.
"""
function elegir(probabilidades)
    u = rand()
    acumulada = 0.0
    for (i, p) in enumerate(probabilidades)
        acumulada += p
        u < acumulada && return i
    end
    return length(probabilidades)      # (por el redondeo, si la suma no llega a 1)
end
