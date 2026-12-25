#============================================================================

Dados.jl — dados, partidas y resultados posibles

Las dos apuestas del capítulo «La apuesta del caballero de Méré»: sacar algún 6
en cuatro tiradas de un dado, o algún doble 6 en veinticuatro de dos dados.

    include("Dados.jl")
    dado()                    # un número del 1 al 6
    gana_con_un_dado()        # ¿ha salido algún 6 en 4 tiradas?
    gana_con_dos_dados()      # ¿ha salido algún doble 6 en 24?

============================================================================#

include("Simular.jl")

"""
    dado() -> Int

Tira un dado equilibrado de seis caras.
"""
dado() = rand(1:6)

"""
    gana_con_un_dado(tiradas = 4) -> Bool

Tira un dado ese número de veces: ¿ha salido algún 6?
"""
gana_con_un_dado(tiradas = 4) = any(dado() == 6 for _ in 1:tiradas)

"""
    gana_con_dos_dados(tiradas = 24) -> Bool

Tira dos dados a la vez ese número de veces: ¿ha salido algún doble 6?
"""
gana_con_dos_dados(tiradas = 24) = any(dado() == 6 && dado() == 6 for _ in 1:tiradas)

"""
    resultados(caras, tiradas) -> Vector

Todos los resultados posibles, uno a uno, al tirar varias veces un dado de ese
número de caras. Son `caras^tiradas`: cuidado con pedir demasiados.
"""
resultados(caras, tiradas) = vec(collect(Iterators.product(ntuple(_ -> 1:caras, tiradas)...)))

"""
    prob_al_menos_uno(p, intentos) -> Float64

La probabilidad de acertar alguna vez en unos intentos independientes, cada uno
con probabilidad `p`: uno menos la de fallarlos todos.
"""
prob_al_menos_uno(p, intentos) = 1 - (1 - p)^intentos
