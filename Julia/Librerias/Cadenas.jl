#============================================================================

Cadenas.jl — cadenas de Márkov: ir de un estado a otro sin recordar

Una cadena se da por su MATRIZ: `P[x, y]` es la probabilidad de pasar de `x` a
`y` en un paso; cada fila suma 1. La del capítulo «Olvidar el principio» es una
web de seis páginas en la que se pulsa siempre un enlace al azar.

    include("Cadenas.jl")
    P = matriz_de_enlaces(ENLACES)
    visitas(P, 1, 1000)            # cuántas veces se pasa por cada página
    estacionaria(P)                # la proporción a la larga

============================================================================#

include("Simular.jl")

"Las seis páginas de la web de ejemplo."
const PAGINAS = ["Portada", "Blog", "Tienda", "Ayuda", "Fotos", "Contacto"]

"A qué páginas enlaza cada una."
const ENLACES = [[2, 3, 4], [1, 5], [1, 4], [1, 6], [2], [1]]

"""
    matriz_de_enlaces(enlaces) -> Matrix

La cadena de quien, en cada página, pulsa uno de sus enlaces al azar.
"""
function matriz_de_enlaces(enlaces)
    P = zeros(length(enlaces), length(enlaces))
    for (x, destinos) in enumerate(enlaces), y in destinos
        P[x, y] += 1 / length(destinos)
    end
    return P
end

"""
    un_paso(P, x) -> Int

El estado siguiente, si ahora se está en `x`.
"""
un_paso(P, x) = elegir(view(P, x, :))

"""
    visitas(P, inicio, pasos) -> Vector{Int}

Cuántas veces se pasa por cada estado en ese número de pasos.
"""
function visitas(P, inicio, pasos)
    veces, x = zeros(Int, size(P, 1)), inicio
    for _ in 1:pasos
        x = un_paso(P, x)
        veces[x] += 1
    end
    return veces
end

"""
    avanzar(reparto, P) -> Vector

Si `reparto[x]` es la probabilidad de estar ahora en `x`, las de estar en cada
estado un paso después.
"""
avanzar(reparto, P) = [sum(reparto[x] * P[x, y] for x in eachindex(reparto)) for y in eachindex(reparto)]

"""
    estacionaria(P) -> Vector

El reparto que no cambia al dar un paso. Se empieza repartiendo por igual y se
avanza muchas veces. (Vale si la cadena olvida su principio.)
"""
function estacionaria(P; pasos = 2000)
    reparto = fill(1 / size(P, 1), size(P, 1))
    for _ in 1:pasos
        reparto = avanzar(reparto, P)
    end
    return reparto
end

"""
    pasos_hasta_encontrarse(P, x, y) -> Int

Dos paseantes salen de `x` y de `y`, y cada uno va por su cuenta. ¿Cuántos pasos
dan hasta coincidir en el mismo estado?
"""
function pasos_hasta_encontrarse(P, x, y)
    pasos = 0
    while x != y
        x, y = un_paso(P, x), un_paso(P, y)
        pasos += 1
    end
    return pasos
end
