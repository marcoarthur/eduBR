# Integração geoespacial com a camada `ellmer` (F6)

## Estado atual (honesto)
- O pacote expõe `as_sf()` (R), mas **não há tools ellmer** que retornem geometrias em massa nem que gerem mapas.
- Tools existentes relevantes: `perfil_escola`, `municipios`, `redes_municipio`, `covariaveis_escola`, `regressao_escolas`, `ivet_socioeconomico`/contexto via persona analista-espacial (conforme `docs/ellmer.md` e prompts).
- Não existem tools para: validação geométrica, reprojeção, Moran/LISA, buffers calculados em tempo real, isócronas.

## Diretrizes para prompts e docs
- O modelo deve **não afirmar** que pode produzir mapas ou análises espaciais estatísticas avançadas sem ferramentas; deve sugerir caminhos em R (`as_sf()`, vignettes/docs) quando apropriado.
- Ao mencionar IVET, reforçar: unidade de análise (raio/setor), referência territorial (ex.: Censo 2022 conforme dados), e que não é vulnerabilidade individual nem causalidade.

## Possíveis tools futuras (baixo custo de tokens)
- Resumo de cobertura geométrica por filtro (ex.: % com coordenada em um recorte) — agregação no banco, retorno tabular pequeno.
- Diagnóstico “sanidade espacial” leve (contagem de vazios/inválidos reportada após `as_sf()` em fluxo assistido) — só se houver função R estável exposta.

## Referências
- `docs/ellmer.md`, `plans/analista-espacial.md`, `docs/geoespacial.md`, `plans/revisao-geoespacial-eduBR.md`.
