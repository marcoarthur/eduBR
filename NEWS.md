# eduBR 0.1.0 (2026-12-28)

Primeira versão numerada. Daqui em diante, cada mudança que um consumidor
(como o EduMaps) precise fixar sobe a versão aqui e ganha uma tag anotada
`vX.Y.Z` no commit do merge. O EduMaps fixa o eduBR pela tag e pelo commit.

## IDEB

* As edições do IDEB vão até 2025. A última edição fica num só lugar,
  `eduBR_ultima_edicao_ideb()`: a lista de edições aceitas, as mensagens e as
  descrições das ferramentas derivam dela. `eduBR_ultima_edicao_ideb()` e
  `eduBR_edicoes_ideb()` são exportadas, para os consumidores não repetirem o
  ano.
* `ideb_agregado` e `regressao_escolas` usam a edição mais recente quando o ano
  não é informado (antes, 2023 fixo).
* IVET, INSE e as covariáveis de pesquisa seguem com 2023 por padrão (o INSE só
  existe em 2023), mas aceitam 2025.

## Desde o commit que o EduMaps fixava (2dc9af9)

* Envelope das ferramentas: `envelope_versao`, `orcamento_restante`,
  `proximo_passo`, `subtipo` nos erros de limite, `cobertura` e `tipos` nos
  metadados.
* Ferramentas novas: `liberar_handle`, `censo_matriculas_serie`, os mínimos da
  educação (SIOPE/FUNDEB) e o resumo transacional agregado (sem dado pessoal).
* Auxiliares geoespaciais (validação de geometria, CRS, área e distância) e CI
  no GitHub Actions.
