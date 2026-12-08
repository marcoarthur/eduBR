# Padrões geoespaciais no eduBR (rascunho)

Este documento complementa `plans/revisao-geoespacial-eduBR.md` e descreve convenções iniciais para trabalho espacial no pacote.

## CRS e unidades

- **Armazenamento/entrada comum**: geometria hex EWKB com SRID **4674** (SIRGAS 2000), como em `as_sf()` e nas tabelas com coluna `geometry`.
- **Visualização em mapas**: geralmente aceitável manter 4674 em `ggplot2::geom_sf()`; para publicações, considere reprojeção explícita com `sf::st_transform()`.
- **Cálculos de área e distância em metros**: **não** use coordenadas em graus (4674) diretamente para métricas lineares/áreas “reais”. Reprojete para um CRS projetado adequado ao território (ex.: UTM por zona / SIRGAS 2000 em metros, como 5880 em alguns fluxos nacionais — escolha deve ser documentada no contexto da análise). Funções auxiliares podem ser adicionadas; até lá, documente sempre o CRS e a unidade.

## Quando usar PostGIS vs R (`sf`)

- **PostGIS**: filtros/joins espaciais pesados, agregações em grandes volumes e quando a lógica já está no banco (melhor desempenho e menos transferência). Prefira quando o recorte espacial é claro e o pipeline já materializa tabelas.
- **R (`sf`)**: exploração interativa, análises estatísticas espaciais (`spdep`, etc.) em amostras ou dados já materializados, visualização. Use `as_sf()` com `n`/filtros para limitar o volume.

## Tratamento de geometria ausente ou inválida

- `as_sf()` mantém linhas sem geometria como geometrias vazias e emite `message()` com contagem. Análises subsequentes devem tratar vazios (`sf::st_is_empty()`).
- Geometrias inválidas podem existir na fonte; valide com `sf::st_is_valid()` e corrija com cuidado (`sf::st_make_valid()`) apenas quando o efeito for compreendido. Futuras versões podem oferecer opções em `as_sf()`/helpers para reportar/validar.

## Limites atuais (importante)

- Não há API estável para buffers, joins espaciais, Moran/LISA, isócronas reais nem garantia de causalidade em análises de entorno (ver `plans/revisao-geoespacial-eduBR.md` e `plans/analista-espacial.md`).
