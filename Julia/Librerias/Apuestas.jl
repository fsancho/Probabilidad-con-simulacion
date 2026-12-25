#============================================================================

Apuestas.jl — repartir una apuesta: la misma media, distinto riesgo

La apuesta del capítulo «La misma media, distinto riesgo»: una moneda; si sale
cara, devuelve 2.20 € por cada euro puesto, y si sale cruz, se pierde. Se puede
poner todo el dinero en una moneda o repartirlo entre muchas.

    include("Apuestas.jl")
    ganancia_repartida(100, 1)      # todo a una moneda: +120 o −100
    ganancia_repartida(100, 100)    # un euro en cada una de cien monedas
    probabilidad_perder(100)        # exacta: 0.184…

También están aquí la esperanza y la varianza de una variable con una cantidad
finita de valores, calculadas con su definición.

============================================================================#

include("Simular.jl")

# ── Media y dispersión de una variable aleatoria ────────────────────────────

"""
    esperanza(valores, probabilidades) -> Float64

La media de los `valores`, cada uno con el peso de su probabilidad.
"""
esperanza(valores, probabilidades) = sum(x * p for (x, p) in zip(valores, probabilidades))

"""
    varianza(valores, probabilidades) -> Float64

La media de los cuadrados de las distancias a la esperanza.
"""
function varianza(valores, probabilidades)
    media = esperanza(valores, probabilidades)
    return esperanza([(x - media)^2 for x in valores], probabilidades)
end

"""
    desviacion(valores, probabilidades) -> Float64

La desviación típica: la raíz cuadrada de la varianza.
"""
desviacion(valores, probabilidades) = sqrt(varianza(valores, probabilidades))

# ── La apuesta ──────────────────────────────────────────────────────────────

"""
    ganancia_repartida(dinero, partes; premio = 2.2, p = 0.5, contagio = 0.0) -> Float64

Reparte el `dinero` entre `partes` monedas iguales, las tira y devuelve lo que
se ha ganado (o perdido, si es negativo). Cada moneda acierta con probabilidad
`p`, y entonces devuelve `premio` euros por euro.

Con `contagio` mayor que 0 las monedas dejan de ser independientes: cada una,
con esa probabilidad, en lugar de tirarse COPIA una moneda común a todas.
"""
function ganancia_repartida(dinero, partes; premio = 2.2, p = 0.5, contagio = 0.0)
    moneda_comun = rand() < p
    aciertos = 0
    for _ in 1:partes
        acierta = rand() < contagio ? moneda_comun : rand() < p
        aciertos += acierta
    end
    return dinero * (premio * aciertos / partes - 1)
end

"""
    pierde(ganancia) -> Bool

¿Se ha perdido dinero? (Con un margen diminuto, para que el redondeo no
convierta un empate en una pérdida.)
"""
pierde(ganancia) = ganancia < -1e-9

"""
    probabilidad_perder(partes; premio = 2.2, p = 0.5) -> Float64

La probabilidad exacta de perder dinero al repartirlo entre `partes` monedas
independientes: se suman las probabilidades de cada número de aciertos con el
que no se recupera lo puesto. La de `k` aciertos se obtiene de la de `k - 1`
(con logaritmos, para que no se haga cero cuando hay muchas monedas).
"""
function probabilidad_perder(partes; premio = 2.2, p = 0.5)
    logaritmo = partes * log(1 - p)                # el de la probabilidad de 0 aciertos
    total = 0.0
    for k in 0:partes
        k > 0 && (logaritmo += log((partes - k + 1) / k) + log(p / (1 - p)))
        pierde(premio * k / partes - 1) && (total += exp(logaritmo))
    end
    return total
end
