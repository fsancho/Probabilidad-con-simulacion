#============================================================================

Paseo.jl — paseos al azar: el dinero de quien juega y el borracho de Pólya

En el capítulo «La ruina del jugador» se empieza con cierto dinero y se juega,
siempre la misma apuesta, hasta llegar a un objetivo o quedarse sin nada. La
probabilidad de ganar cada apuesta es, si no se dice otra, la del rojo en la
ruleta: 18/37.

    include("Paseo.jl")
    jugar_hasta(50, 100)               # (llega = false, apuestas = 1243)
    jugar_hasta(50, 100; apuesta = 50) # todo de golpe
    prob_objetivo(50, 100)             # exacta: 0.0628

============================================================================#

include("Simular.jl")

"""
    jugar_hasta(dinero, objetivo; apuesta = 1, p = 18 / 37) -> NamedTuple

Juega hasta reunir el objetivo o quedarse sin nada. Dice si `llega` y cuántas
`apuestas` ha hecho.
"""
function jugar_hasta(dinero, objetivo; apuesta = 1, p = 18 / 37)
    apuestas = 0
    while 0 < dinero < objetivo
        dinero += rand() < p ? apuesta : -apuesta
        apuestas += 1
    end
    return (; llega = dinero >= objetivo, apuestas)
end

"""
    historia_del_dinero(dinero, objetivo; apuesta = 1, p = 18 / 37) -> Vector

El dinero que se tiene tras cada apuesta, hasta el final de la partida.
"""
function historia_del_dinero(dinero, objetivo; apuesta = 1, p = 18 / 37)
    historia = [dinero]
    while 0 < dinero < objetivo
        dinero += rand() < p ? apuesta : -apuesta
        push!(historia, dinero)
    end
    return historia
end

"""
    prob_objetivo(dinero, objetivo, p = 18 / 37) -> Float64

La probabilidad exacta de llegar al objetivo antes que a cero, apostando de uno
en uno.
"""
function prob_objetivo(dinero, objetivo, p = 18 / 37)
    p == 1 / 2 && return dinero / objetivo
    r = (1 - p) / p
    return (r^dinero - 1) / (r^objetivo - 1)
end

"""
    pasos_hasta_volver(dimension; maximo = 10_000) -> Int

Un paseo por una cuadrícula de esa dimensión: en cada paso se elige una
dirección al azar y se avanza una casilla. Devuelve cuántos pasos tarda en
volver al punto de partida, o 0 si no ha vuelto tras el `maximo`.
"""
function pasos_hasta_volver(dimension; maximo = 10_000)
    lugar = zeros(Int, dimension)
    for paso in 1:maximo
        lugar[rand(1:dimension)] += rand((-1, 1))
        iszero(lugar) && return paso
    end
    return 0
end
