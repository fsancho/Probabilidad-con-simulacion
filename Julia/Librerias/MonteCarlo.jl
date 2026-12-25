#============================================================================

MonteCarlo.jl — calcular volúmenes e integrales promediando puntos al azar

Una integral es una media, y una media se estima con una muestra. Todas las
funciones de este fichero devuelven lo estimado CON SU ERROR.

    include("MonteCarlo.jl")
    con_error([2.0, 3.0, 4.0])                       # (valor = 3.0, error = …)
    integral_azar(en_la_bola, 10, 100_000)           # el volumen en dimensión 10
    integral_rejilla(en_la_bola, 10, 4)              # lo mismo con una rejilla

============================================================================#

include("Simular.jl")

"""
    con_error(valores) -> (valor, error)

La media de los valores y su error típico, la desviación típica entre √n.
"""
function con_error(valores)
    n = length(valores)
    media = sum(valores) / n
    varianza = sum(abs2, valores .- media) / (n - 1)
    return (valor = media, error = sqrt(varianza / n))
end

"Vale 1 si el punto está a distancia 1 o menos del centro, y 0 si no."
en_la_bola(x) = sum(abs2, x) <= 1 ? 1.0 : 0.0

"""
    integral_azar(f, d, n) -> (valor, error)

La integral de `f` en el cubo de lado 2 centrado en el origen, en dimensión `d`,
con `n` puntos al azar.
"""
function integral_azar(f, d, n)
    x = zeros(d)
    valores = zeros(n)
    for i in 1:n
        for j in 1:d
            x[j] = 2rand() - 1
        end
        valores[i] = 2.0^d * f(x)
    end
    return con_error(valores)
end

"""
    integral_rejilla(f, d, k) -> Real

La misma integral con una rejilla regular de `k` puntos por eje: `k^d` en total.
"""
function integral_rejilla(f, d, k)
    eje = [(2i - 1) / k - 1 for i in 1:k]
    suma = sum(f, Iterators.product(ntuple(_ -> eje, d)...))
    return suma * (2 / k)^d
end

"""
    volumen_bola(d) -> Real

El volumen exacto de la bola de radio 1 en dimensión `d`.
"""
volumen_bola(d) = d == 0 ? 1.0 : d == 1 ? 2.0 : 2π / d * volumen_bola(d - 2)
