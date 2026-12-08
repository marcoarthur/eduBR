# Modelagem espacial (F4, avaliação)

## Princípio
Evitar “função mágica” que oculte escolhas metodológicas (pesos espaciais, especificação, diagnóstico). Preferir **receitas documentadas** que conectem:
- dados preparados via `eduBR` (handles/`covariaveis_*`, `as_sf()` quando necessário),
- matrizes de pesos (`spdep`) ou alternativas,
- modelos (ex.: `spatialreg`/SAR/SEM/SLX) com comparação a modelos aspatiais já produzidos por `regressao_escolas`/`executar_regressao` quando fizer sentido.

## Tarefas sugeridas
1. Vignette: “Regressão com dependência espacial — exemplo guiado” (dados sintéticos ou recorte pequeno documentado).
2. Checklist metodológico: MAUP, independência entre raios IVET, autocorrelação em resíduos, sensibilidade à definição de vizinhança.
3. Decidir se há valor em wrappers finos no pacote ou só documentação + exemplos.

## Fora de escopo imediato
Implementar GWR em produção sem estudo de interpretabilidade e desempenho.
