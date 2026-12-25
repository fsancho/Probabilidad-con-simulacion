#============================================================================

Campana.jl — la distribución normal y las sumas que se le parecen

Para el capítulo «La campana aparece sola». La normal ESTÁNDAR tiene media 0 y
desviación típica 1; las demás se obtienen estirándola y moviéndola.

    include("Campana.jl")
    campana(0)                 # la altura de la curva: 0.3989
    prob_normal(-1, 1)         # el área entre −1 y 1: 0.6827
    dado_raro()                # un dado que casi siempre da 1

============================================================================#

include("Simular.jl")

"""
    campana(x) -> Float64

La densidad de la distribución normal estándar.
"""
campana(x) = exp(-x^2 / 2) / sqrt(2π)

"""
    prob_normal(a, b) -> Float64

La probabilidad de que una normal estándar caiga entre `a` y `b` (que pueden ser
infinitos): el área bajo la campana, sumando dos mil trapecios. Más allá de ±10
no queda nada que sumar.
"""
function prob_normal(a, b)
    a, b = max(a, -10), min(b, 10)
    a < b || return 0.0
    trozos = 2000
    ancho = (b - a) / trozos
    interiores = sum(campana(a + k * ancho) for k in 1:trozos-1)
    return ancho * (interiores + (campana(a) + campana(b)) / 2)
end

"""
    dado_raro() -> Int

Un dado muy desequilibrado: da 1 siete veces de cada diez, y 6 una de cada
diez. Su media es 1.9 y su varianza, 2.69.
"""
function dado_raro()
    u = rand()
    return u < 0.7 ? 1 : u < 0.8 ? 2 : u < 0.9 ? 4 : 6
end

"""
    tipificar(valores, media, desviacion) -> Vector

Cada valor, medido en desviaciones típicas desde la media.
"""
tipificar(valores, media, desviacion) = (valores .- media) ./ desviacion
