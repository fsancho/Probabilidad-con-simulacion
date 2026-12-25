#============================================================================

Sistemas.jl — sistemas de juego: cuánto apostar según lo que ha pasado

Un SISTEMA es una función que recibe el dinero que se tiene y cuántas veces
seguidas se acaba de perder, y dice cuánto apostar en la tirada siguiente. No
puede ver el futuro: eso es todo lo que se le pide.

    include("Sistemas.jl")
    una_noche(doblar, 1000, 100)       # con cuánto se acaba y cuánto se apostó
    esperar_patron("CCX")              # tiradas de una moneda hasta que sale

============================================================================#

include("Simular.jl")

"Apostar siempre un euro."
siempre_uno(dinero, perdidas) = 1.0

"Un euro, y el doble cada vez que se pierde."
doblar(dinero, perdidas) = 2.0^perdidas

"La décima parte de lo que se tiene."
una_decima(dinero, perdidas) = dinero / 10

"Esperar a que se falle tres veces seguidas, y entonces apostar diez euros."
esperar_racha(dinero, perdidas) = perdidas >= 3 ? 10.0 : 0.0

"""
    una_noche(sistema, dinero, tiradas; p) -> (dinero, apostado)

Una noche en la ruleta, apostando a rojo lo que diga el sistema (o lo que quede,
si no llega). Devuelve el dinero final y la suma de todo lo apostado.
"""
function una_noche(sistema, dinero, tiradas; p = 18 / 37)
    dinero, perdidas, apostado = float(dinero), 0, 0.0
    for _ in 1:tiradas
        apuesta = min(sistema(dinero, perdidas), dinero)
        apostado += apuesta
        if rand() < p
            dinero, perdidas = dinero + apuesta, 0
        else
            dinero, perdidas = dinero - apuesta, perdidas + 1
        end
    end
    return (dinero = dinero, apostado = apostado)
end

"""
    esperar_patron(patron) -> Int

Tira una moneda, cara (C) o cruz (X), hasta que las últimas tiradas forman el
patrón. ¿Cuántas ha hecho falta?
"""
function esperar_patron(patron)
    patron, tiradas = collect(patron), Char[]
    while length(tiradas) < length(patron) || tiradas[end-length(patron)+1:end] != patron
        push!(tiradas, rand(('C', 'X')))
    end
    return length(tiradas)
end
