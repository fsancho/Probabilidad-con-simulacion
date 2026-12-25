#============================================================================

Encuestas.jl — preguntar a unos pocos para saber de muchos

Para el capítulo «Preguntar a mil para saber de millones». Una encuesta
devuelve la PROPORCIÓN de respuestas favorables.

    include("Encuestas.jl")
    encuesta(0.52, 1000)                      # población inmensa
    encuesta_en(10_000, 5200, 1000)           # población concreta, sin repetir
    intervalo_confianza(0.532, 1000)          # (0.501, 0.563)

============================================================================#

include("Simular.jl")

"""
    encuesta(p, n) -> Float64

Pregunta a `n` personas elegidas al azar en una población muy grande, en la que
una proporción `p` está a favor. Devuelve la proporción de respuestas a favor.
"""
encuesta(p, n) = count(rand() < p for _ in 1:n) / n

"""
    encuesta_en(habitantes, favorables, n) -> Float64

Pregunta a `n` personas DISTINTAS de una población con ese número de habitantes,
de los que están a favor los `favorables` primeros.
"""
function encuesta_en(habitantes, favorables, n)
    preguntadas = Set{Int}()
    while length(preguntadas) < n
        push!(preguntadas, rand(1:habitantes))
    end
    return count(<=(favorables), preguntadas) / n
end

"""
    encuesta_voluntaria(p, n; contesta_favor, contesta_contra) -> Float64

Se pregunta a mucha gente, pero no toda contesta: cada persona lo hace con una
probabilidad que depende de lo que opina. Se para al reunir `n` respuestas.
"""
function encuesta_voluntaria(p, n; contesta_favor, contesta_contra)
    respuestas, favorables = 0, 0
    while respuestas < n
        a_favor = rand() < p
        if rand() < (a_favor ? contesta_favor : contesta_contra)
            respuestas += 1
            favorables += a_favor
        end
    end
    return favorables / n
end

"""
    intervalo_confianza(proporcion, n; z = 1.96) -> (desde, hasta)

El intervalo de confianza de una proporción observada en `n` respuestas. Con
`z = 1.96`, al 95 %.
"""
function intervalo_confianza(proporcion, n; z = 1.96)
    margen = z * sqrt(proporcion * (1 - proporcion) / n)
    return (proporcion - margen, proporcion + margen)
end
