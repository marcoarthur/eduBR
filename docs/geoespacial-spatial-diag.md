# Diagnósticos espaciais (F3, rascunho)

## Objetivo
Fornecer funções em R para diagnósticos de autocorrelação espacial (ex.: Moran’s I global/local) sobre objetos `sf` derivados do `eduBR`, sem afirmações causais automáticas.

## Escopo mínimo sugerido
- Entrada: `sf` com geometria válida, variável numérica, definição de pesos espaciais (vizinhança por contiguidade ou distância com limiar), CRS consistente.
- Saída: tibble/lista com estatística, expectativa, variância, p-valor (quando aplicável) e metadados (método de pesos, CRS).
- Dependências opcionais: `spdep` (em `Suggests`), com mensagens claras se ausente.

## Não incluso nesta fase
- Correção automática de borda, escolha “ótima” de pesos sem critério documentado, mapas automáticos interpretativos como conclusão.

## Exemplo conceitual (não implementado)
```r
# diag <- eduBR_moran_global(sf_obj, var = "ideb_medio", pesos = "queen")
```

## Referências
- `docs/geoespacial.md`, `plans/revisao-geoespacial-eduBR.md`.
