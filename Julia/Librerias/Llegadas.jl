#============================================================================

Llegadas.jl — cosas que ocurren en el tiempo: autobuses, llamadas, averías

Las llegadas del capítulo «El autobús que siempre tarda» son una lista ORDENADA
de instantes, en minutos.

    include("Llegadas.jl")
    autobuses = llegadas_esparcidas(6000, 60_000)   # 6000 en 60000 minutos
    espera(autobuses, 1234.5)                       # hasta el siguiente
    intervalo(autobuses, 1234.5)                    # lo que dura el hueco

============================================================================#

include("Simular.jl")

# ── Maneras de llegar ───────────────────────────────────────────────────────

"""
    llegadas_esparcidas(cuantas, duracion) -> Vector

Esparce al azar ese número de llegadas entre 0 y `duracion`: cada una cae en
un instante cualquiera, sin mirar a las demás.
"""
llegadas_esparcidas(cuantas, duracion) = sort(duracion .* rand(cuantas))

"""
    llegadas_con_huecos(hueco, cuantas) -> Vector

Llegadas una detrás de otra: `hueco` es un experimento (una función sin
argumentos) que da lo que tarda en venir la siguiente.
"""
llegadas_con_huecos(hueco, cuantas) = cumsum(repetir(hueco, cuantas))

"""
    exponencial(media) -> Float64

Un tiempo al azar con distribución exponencial de esa `media`.
"""
exponencial(media) = -media * log(1 - rand())

# ── Llegar a la parada ──────────────────────────────────────────────────────

"""
    espera(llegadas, instante) -> Float64

Lo que falta, desde ese `instante`, para la siguiente llegada.
"""
function espera(llegadas, instante)
    siguiente = searchsortedfirst(llegadas, instante)
    return llegadas[siguiente] - instante
end

"""
    intervalo(llegadas, instante) -> Float64

Lo que dura el hueco, entre dos llegadas seguidas, en que cae el `instante`.
"""
function intervalo(llegadas, instante)
    siguiente = searchsortedfirst(llegadas, instante)
    return llegadas[siguiente] - llegadas[siguiente - 1]
end

"""
    instante_al_azar(llegadas) -> Float64

Un momento cualquiera entre la primera llegada y la última, todos por igual.
"""
instante_al_azar(llegadas) = llegadas[1] + (llegadas[end] - llegadas[1]) * (1 - rand())

"""
    por_tramos(llegadas, tramo) -> Vector{Int}

Cuántas llegadas hay en cada tramo de esa duración (cada hora, si `tramo` es
60), sin contar el último, que puede quedar incompleto.
"""
function por_tramos(llegadas, tramo)
    cuentas = zeros(Int, floor(Int, llegadas[end] / tramo))
    for llegada in llegadas
        k = floor(Int, llegada / tramo) + 1
        k <= length(cuentas) && (cuentas[k] += 1)
    end
    return cuentas
end

# ── La distribución de Poisson ──────────────────────────────────────────────

"""
    prob_poisson(k, media) -> Float64

La probabilidad de que ocurran `k` cosas cuando se esperan `media`.
"""
prob_poisson(k, media) = exp(-media) * prod(media / i for i in 1:k; init = 1.0)
