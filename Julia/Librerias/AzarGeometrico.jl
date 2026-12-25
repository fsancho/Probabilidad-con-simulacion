#============================================================================

AzarGeometrico.jl — elegir figuras al azar: cuerdas y agujas

Las cuerdas del capítulo «Elegir una cuerda al azar» son de una circunferencia
de radio 1 y centro en el origen. Una cuerda son sus dos extremos, `(A, B)`,
cada uno con sus coordenadas `(x, y)`.

    include("AzarGeometrico.jl")
    cuerda = cuerda_por_extremos()
    longitud(cuerda), es_larga(cuerda)

    cruces = count(cruza_aguja() for _ in 1:1000)     # la aguja de Buffon

============================================================================#

include("Simular.jl")

# ── Cuerdas ─────────────────────────────────────────────────────────────────

"""
    punto_del_borde(angulo) -> (x, y)

El punto de la circunferencia que está a ese ángulo.
"""
punto_del_borde(angulo) = (cos(angulo), sin(angulo))

"""
    cuerda_perpendicular(angulo, distancia) -> (A, B)

La cuerda perpendicular al radio de ese `angulo`, que lo corta a esa
`distancia` del centro (entre 0 y 1).
"""
function cuerda_perpendicular(angulo, distancia)
    mitad_del_arco = acos(distancia)
    return (punto_del_borde(angulo - mitad_del_arco), punto_del_borde(angulo + mitad_del_arco))
end

"""
    cuerda_por_extremos() -> (A, B)

Una cuerda al azar: se eligen dos puntos de la circunferencia y se unen.
"""
cuerda_por_extremos() = (punto_del_borde(2π * rand()), punto_del_borde(2π * rand()))

"""
    cuerda_por_radio() -> (A, B)

Una cuerda al azar: se elige un radio, un punto de ese radio y se traza por él
la perpendicular.
"""
cuerda_por_radio() = cuerda_perpendicular(2π * rand(), rand())

"""
    cuerda_por_centro() -> (A, B)

Una cuerda al azar: se elige un punto del círculo, y se traza la cuerda que lo
tiene como punto medio. El punto se busca tirando a un cuadrado hasta acertar
en el círculo.
"""
function cuerda_por_centro()
    while true
        x, y = 2rand() - 1, 2rand() - 1
        distancia = hypot(x, y)
        0 < distancia < 1 && return cuerda_perpendicular(atan(y, x), distancia)
    end
end

"""
    cuerda_por_paja(; suelo = 50) -> (A, B)

Una cuerda al azar: se tira una paja muy larga a un suelo circular de radio
`suelo`, sin apuntar, y se repite hasta que corta la circunferencia pequeña.
La paja cae en un punto cualquiera del suelo y en una dirección cualquiera.
"""
function cuerda_por_paja(; suelo = 50)
    while true
        x, y = suelo * (2rand() - 1), suelo * (2rand() - 1)
        hypot(x, y) < suelo || continue
        perpendicular = 2π * rand()              # el ángulo de la perpendicular a la paja
        distancia = x * cos(perpendicular) + y * sin(perpendicular)
        0 <= distancia < 1 && return cuerda_perpendicular(perpendicular, distancia)
    end
end

"""
    longitud(cuerda) -> Float64

La distancia entre los extremos de la cuerda.
"""
longitud(((x1, y1), (x2, y2))) = hypot(x2 - x1, y2 - y1)

"""
    distancia_al_centro(cuerda) -> Float64

La distancia del centro de la circunferencia al punto medio de la cuerda.
"""
distancia_al_centro(((x1, y1), (x2, y2))) = hypot((x1 + x2) / 2, (y1 + y2) / 2)

"""
    es_larga(cuerda) -> Bool

¿Es más larga que el lado del triángulo equilátero inscrito, que mide √3?
"""
es_larga(cuerda) = longitud(cuerda) > sqrt(3)

# ── La aguja de Buffon ──────────────────────────────────────────────────────

"""
    cruza_aguja(; largo = 1, separacion = 1) -> Bool

Tira una aguja de ese `largo` a un suelo de tablas de anchura `separacion` y
dice si cruza una junta. Solo importan dos cosas: a qué distancia de la junta
más próxima cae su centro y qué ángulo forma con las juntas.
"""
function cruza_aguja(; largo = 1, separacion = 1)
    distancia = rand() * separacion / 2
    angulo = rand() * π / 2
    return distancia <= largo / 2 * sin(angulo)
end
