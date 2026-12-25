#============================================================================

Metropolis.jl — pasear por un conjunto enorme visitando más lo que más pesa

El método de Metropolis solo necesita dos cosas: un PESO para cada estado
(salvo un factor, y mejor su logaritmo) y una manera de PROPONER un cambio.

    include("Metropolis.jl")
    pesos = [1, 2, 3, 4]
    paseo = metropolis(x -> log(pesos[x]), x -> mod1(x + rand((-1, 1)), 4), 1, 10_000)

La segunda parte lo usa para leer un mensaje cifrado: cada estado es una CLAVE,
y su peso, lo que se parece al castellano el texto que da.

============================================================================#

include("Simular.jl")
include("Quijote.jl")

"""
    metropolis(log_peso, proponer, inicio, pasos) -> Vector

El paseo de Metropolis. En cada paso se propone un cambio, y se acepta siempre si
el peso sube; si baja, con probabilidad el cociente de los pesos.
"""
function metropolis(log_peso, proponer, inicio, pasos)
    x, peso = inicio, log_peso(inicio)
    paseo = [x]
    for _ in 1:pasos
        nuevo = proponer(x)
        peso_nuevo = log_peso(nuevo)
        if log(rand()) < peso_nuevo - peso
            x, peso = nuevo, peso_nuevo
        end
        push!(paseo, x)
    end
    return paseo
end

# ── Los mensajes ──

"Las 27 letras de los mensajes: de la a la z, sin ñ, y el espacio."
const LETRAS = [collect('a':'z'); ' ']

"""
    a_numeros(texto) -> Vector{Int}

El lugar de cada letra del texto en `LETRAS`.
"""
a_numeros(texto) = [letra == ' ' ? 27 : letra - 'a' + 1 for letra in texto]

"""
    a_texto(numeros) -> String

Lo contrario: las letras que están en esos lugares.
"""
a_texto(numeros) = join(LETRAS[numeros])

"""
    parejas(numeros) -> Matrix{Int}

Cuántas veces va cada letra (fila) justo antes de cada otra (columna).
"""
function parejas(numeros)
    cuenta = zeros(Int, 27, 27)
    for i in 2:length(numeros)
        cuenta[numeros[i-1], numeros[i]] += 1
    end
    return cuenta
end

"""
    log_transiciones(texto) -> Matrix

El logaritmo de la probabilidad de pasar de una letra a otra, aprendida del texto.
Se suma 1 a cada pareja para que ninguna sea imposible.
"""
function log_transiciones(texto)
    cuenta = parejas(a_numeros(texto)) .+ 1
    return log.(cuenta ./ sum(cuenta; dims = 2))
end

"""
    verosimilitud(cuenta, clave, M) -> Real

El logaritmo de la probabilidad del texto descifrado con esa clave, a partir de
las parejas del mensaje cifrado.
"""
function verosimilitud(cuenta, clave, M)
    suma = 0.0
    for j in 1:27, i in 1:27
        cuenta[i, j] > 0 && (suma += cuenta[i, j] * M[clave[i], clave[j]])
    end
    return suma
end

"""
    cambiar_dos(clave) -> Vector{Int}

La misma clave, con dos letras intercambiadas al azar.
"""
function cambiar_dos(clave)
    nueva = copy(clave)
    i, j = rand(1:length(clave)), rand(1:length(clave))
    nueva[i], nueva[j] = clave[j], clave[i]
    return nueva
end

"Las letras, de la más frecuente a la menos, en el comienzo del Quijote."
const POR_FRECUENCIA = sortperm(vec(sum(parejas(a_numeros(QUIJOTE)); dims = 1)); rev = true)

"""
    clave_por_frecuencia(cifrado) -> Vector{Int}

Una primera clave: la letra más frecuente del mensaje será la más frecuente del
castellano, la segunda la segunda, y así todas.
"""
function clave_por_frecuencia(cifrado)
    clave = zeros(Int, 27)
    clave[sortperm([count(==(letra), cifrado) for letra in 1:27]; rev = true)] = POR_FRECUENCIA
    return clave
end
