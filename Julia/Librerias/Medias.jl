#============================================================================

Medias.jl — medias que se asientan y medias que no

La ruleta europea tiene 37 casillas: 18 rojas, 18 negras y el cero. Quien
apuesta un euro al rojo gana otro o lo pierde. Aquí se mira desde el lado del
casino, para el capítulo «Por qué funciona simular».

    include("Medias.jl")
    apuesta_al_rojo()          # lo que gana el casino: +1 o −1
    ganancia_casino(1000)      # tras mil apuestas
    cauchy()                   # un azar sin media

============================================================================#

include("Simular.jl")

"""
    apuesta_al_rojo() -> Int

Lo que gana el casino con una apuesta de un euro al rojo: +1 si no sale (19 de
las 37 casillas) y −1 si sale.
"""
apuesta_al_rojo() = rand(1:37) <= 18 ? -1 : 1

"""
    ganancia_casino(apuestas) -> Int

Lo que lleva ganado el casino tras ese número de apuestas de un euro.
"""
ganancia_casino(apuestas) = sum(apuesta_al_rojo() for _ in 1:apuestas)

"""
    cauchy() -> Float64

Un faro está a distancia 1 de una costa recta y gira. Se enciende un instante,
en un ángulo cualquiera, y se apunta el punto de la costa que ilumina: es la
distribución de Cauchy.
"""
cauchy() = tan(π * (rand() - 0.5))

"""
    caminos(experimento, veces, cuantos) -> Matrix

Varias series de medias acumuladas, una por columna: para ver si todas acaban en
el mismo sitio.
"""
caminos(experimento, veces, cuantos) =
    reduce(hcat, [medias_acumuladas(repetir(experimento, veces)) for _ in 1:cuantos])
