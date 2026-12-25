#============================================================================

Album.jl — completar un álbum de cromos (el problema del coleccionista)

Un álbum tiene `n` cromos. Se compran de uno en uno y cada compra trae uno al
azar. Aquí están la simulación del álbum y las fórmulas del capítulo
«Completar el álbum», para poder compararlas.

    include("Album.jl")
    llegadas = completar_album(50)   # en qué compra llegó cada cromo nuevo
    last(llegadas)                   # cuántas compras hicieron falta
    compras_esperadas(50)            # lo que dice la teoría: 224.96…

============================================================================#

include("Simular.jl")

"""
    completar_album(n; probabilidades = nothing) -> Vector{Int}

Compra cromos hasta completar un álbum de `n`. Devuelve las LLEGADAS: la
posición `k` dice en qué compra apareció el `k`-ésimo cromo distinto. La última
es, por tanto, el número total de compras.

Si no se dan `probabilidades`, todos los cromos son igual de frecuentes.
"""
function completar_album(n; probabilidades = nothing)
    tengo = falses(n)
    llegadas = Int[]
    compras = 0
    while length(llegadas) < n
        compras += 1
        cromo = probabilidades === nothing ? rand(1:n) : elegir(probabilidades)
        if !tengo[cromo]
            tengo[cromo] = true
            push!(llegadas, compras)
        end
    end
    return llegadas
end

"""
    compras_album(n; probabilidades = nothing) -> Int

Cuántas compras hacen falta para completar un álbum de `n` cromos (una
simulación: cada vez sale un número).
"""
compras_album(n; probabilidades = nothing) = last(completar_album(n; probabilidades = probabilidades))

"""
    esperas(llegadas) -> Vector{Int}

Cuántas compras costó cada cromo nuevo: la diferencia entre cada llegada y la
anterior.
"""
esperas(llegadas) = diff([0; llegadas])

"""
    compras_grupo(n, personas) -> Int

Cuántas compras hacen falta, entre todas, para que un grupo de `personas` que
se cambian los repetidos complete un álbum de `n` cromos para cada una: hay que
reunir `personas` copias de cada cromo.
"""
function compras_grupo(n, personas)
    copias = zeros(Int, n)
    completos = 0                      # cromos de los que ya hay para todos
    compras = 0
    while completos < n
        compras += 1
        cromo = rand(1:n)
        copias[cromo] += 1
        copias[cromo] == personas && (completos += 1)
    end
    return compras
end

# ── Las fórmulas ────────────────────────────────────────────────────────────

"""
    armonico(n) -> Float64

El número armónico 1 + 1/2 + 1/3 + … + 1/n.
"""
armonico(n) = sum(1 / k for k in 1:n; init = 0.0)

"""
    compras_esperadas(n) -> Float64

La esperanza del número de compras para completar un álbum de `n` cromos
igual de frecuentes: n · (1 + 1/2 + … + 1/n).
"""
compras_esperadas(n) = n * armonico(n)

"""
    distintos_esperados(n, compras) -> Float64

La esperanza del número de cromos distintos que se tienen tras esas `compras`:
n · (1 − (1 − 1/n)^compras).
"""
distintos_esperados(n, compras) = n * (1 - (1 - 1 / n)^compras)
