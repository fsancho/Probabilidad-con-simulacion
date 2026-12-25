#============================================================================

Coincidencias.jl — cumpleaños repetidos y otras coincidencias

Los cumpleaños del capítulo «Cumpleaños repetidos» son números del 1 al 365. Lo
mismo sirve para cualquier reparto de cosas en casillas: `dias` es el número de
casillas.

    include("Coincidencias.jl")
    hay_repetidos(fechas(23))        # ¿coinciden dos de 23 personas?
    personas_hasta_repetir()         # ¿cuántas entran hasta que dos coinciden?
    prob_coincidencia(23)            # exacta: 0.507…

============================================================================#

include("Simular.jl")

"""
    fechas(personas; dias = 365) -> Vector{Int}

El cumpleaños de cada persona: un día cualquiera, todos igual de probables.
"""
fechas(personas; dias = 365) = rand(1:dias, personas)

"""
    hay_repetidos(lista) -> Bool

¿Hay dos elementos iguales en la lista?
"""
hay_repetidos(lista) = !allunique(lista)

"""
    parejas_iguales(lista) -> Int

Cuántas parejas de elementos coinciden. (Tres iguales forman tres parejas.)
"""
parejas_iguales(lista) = count(lista[i] == lista[j] for i in eachindex(lista) for j in i+1:length(lista))

"""
    personas_hasta_repetir(; dias = 365) -> Int

Van entrando personas en una sala, y se para en cuanto dos cumplen años el
mismo día. Devuelve cuántas han entrado.
"""
function personas_hasta_repetir(; dias = 365)
    ocupados = falses(dias)
    personas = 0
    while true
        dia = rand(1:dias)
        personas += 1
        ocupados[dia] && return personas
        ocupados[dia] = true
    end
end

"""
    prob_coincidencia(personas; dias = 365) -> Float64

La probabilidad exacta de que al menos dos personas coincidan: uno menos la de
que cada una caiga en un día que las anteriores han dejado libre.
"""
prob_coincidencia(personas; dias = 365) =
    1 - prod((dias - ya) / dias for ya in 0:personas-1; init = 1.0)
