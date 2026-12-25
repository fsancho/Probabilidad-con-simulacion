#============================================================================

Diagnostico.jl — pruebas médicas, informes y otras pistas que pueden fallar

La enfermedad del capítulo «Un positivo que casi nunca lo es» la tiene una de
cada mil personas. La prueba detecta al 99 % de las enfermas, y da positivo por
error en el 5 % de las sanas.

    include("Diagnostico.jl")
    persona = persona_al_azar()       # (enferma = false, positivo = false)
    bayes(1 / 1000, 0.99, 0.05)       # 0.0194: enferma, si ha dado positivo

También está aquí el concurso de las tres puertas.

============================================================================#

include("Simular.jl")

"""
    prueba(enferma; detecta = 0.99, falsos = 0.05) -> Bool

Hace la prueba a una persona y dice si da positivo: con probabilidad `detecta`
si está enferma y con probabilidad `falsos` si está sana.
"""
prueba(enferma; detecta = 0.99, falsos = 0.05) = rand() < (enferma ? detecta : falsos)

"""
    persona_al_azar(; frecuencia = 1 / 1000, detecta = 0.99, falsos = 0.05) -> NamedTuple

Una persona cualquiera de la población, ya con su prueba hecha: `enferma` y
`positivo`.
"""
function persona_al_azar(; frecuencia = 1 / 1000, detecta = 0.99, falsos = 0.05)
    enferma = rand() < frecuencia
    return (; enferma, positivo = prueba(enferma; detecta, falsos))
end

"""
    bayes(previa, si_cierto, si_falso) -> Float64

La probabilidad de una hipótesis tras ver una pista, con el teorema de Bayes.
`previa` es la de antes de verla; `si_cierto` y `si_falso`, la probabilidad de
que la pista aparezca si la hipótesis es cierta y si es falsa.
"""
function bayes(previa, si_cierto, si_falso)
    cierta_y_pista = previa * si_cierto
    falsa_y_pista = (1 - previa) * si_falso
    return cierta_y_pista / (cierta_y_pista + falsa_y_pista)
end

"""
    concurso(cambia; sabe = true) -> Symbol

El concurso de las tres puertas. Se elige una, el presentador abre otra, y se
`cambia` o no a la que queda. Si el presentador `sabe` dónde está el coche,
nunca lo enseña; si no, abre una de las otras dos al azar. Devuelve `:coche`,
`:cabra` o `:anulado` (si al abrir la puerta aparece el coche).
"""
function concurso(cambia; sabe = true)
    coche, elegida = rand(1:3), rand(1:3)
    cerradas = [puerta for puerta in 1:3 if puerta != elegida]
    abierta = sabe ? rand(filter(!=(coche), cerradas)) : rand(cerradas)
    abierta == coche && return :anulado
    final = cambia ? only(filter(!=(abierta), cerradas)) : elegida
    return final == coche ? :coche : :cabra
end
