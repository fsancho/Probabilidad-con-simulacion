#============================================================================

Fabrica.jl — fabricar azar: primero números entre 0 y 1; con ellos, lo demás

Un GENERADOR es una función sin argumentos que da un número entre 0 y 1 cada vez
que se la llama. `rand` lo es. También lo son los de este fichero, que se hacen
con una multiplicación y un resto.

    include("Fabrica.jl")
    azar = congruencial(2026)              # uno propio, a partir de una semilla
    azar(), azar(), azar()
    por_inversa(u -> -log(1 - u), azar)    # una espera exponencial
    por_rechazo(x -> x * (1 - x), 0.25, 0, 1, azar)

============================================================================#

include("Simular.jl")

"""
    congruencial(semilla; a, c, m) -> generador

Un generador congruencial lineal: guarda un número `x` y cada vez lo cambia por
el resto de `a*x + c` entre `m`. Da `x / m`.
"""
function congruencial(semilla; a = 16807, c = 0, m = 2^31 - 1)
    x = semilla
    return function ()
        x = mod(a * x + c, m)
        return x / m
    end
end

"""
    por_inversa(inversa, azar) -> Real

Un valor de la distribución que tiene esa función INVERSA de la de distribución.
"""
por_inversa(inversa, azar = rand) = inversa(azar())

"""
    por_rechazo(f, altura, a, b, azar) -> Real

Un valor entre `a` y `b` con densidad proporcional a `f`, que no pasa de
`altura`: se lanzan puntos al rectángulo hasta que uno cae debajo de la curva.
"""
function por_rechazo(f, altura, a, b, azar = rand)
    while true
        x = a + (b - a) * azar()
        y = altura * azar()
        y <= f(x) && return x
    end
end

"""
    dos_normales(azar) -> (Real, Real)

Dos valores normales independientes, de media 0 y desviación típica 1, por el
método de Box y Muller: un radio y un ángulo al azar.
"""
function dos_normales(azar = rand)
    radio = sqrt(-2 * log(1 - azar()))
    angulo = 2π * azar()
    return (radio * cos(angulo), radio * sin(angulo))
end
