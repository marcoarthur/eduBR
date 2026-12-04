# Contrato de API (resumo)

Este documento descreve, de forma resumida, as assinaturas principais do `eduBR` para uso programático (incluindo contextos de acesso gerenciado).

## Conexão

- `conecta(service = "edumaps", ...)` — cria conexão DBI via `~/.pg_service.conf`.

## Objetos lazy e materialização

- Objetos retornados por funções de domínio são “lazy” (`tbl` dbplyr).
- `consulta(x)`, `conexao(x)`, `as_tibble(x)`, `coletar(x, n = ...)`, `exportar(x, ...)`.

## Domínios principais (exemplos)

- Escolas/municípios/redes: `escolas()`, `escola()`, `municipios()`, `municipio()`, `redes()`, `rede_municipio()`.
- IDEB/INEP: `ideb()`, `ideb_regiao()`, `tendencia_regiao()`.
- Ranking: `ranking_escola(municipio, ano, etapa, rede, ...)`.
- IVET/entorno: `ivet_socioeconomico()` / `entorno_escola()`, `ivet_contexto_socioeconomico()` / `entorno_contexto()`.
- Censo/covariáveis: `censo_escolar()`, `censo_docentes()`, `covariaveis_escola()`, `features_escola()`.
- Regressão declarativa: `especificar_regressao()`, `executar_regressao()`, `coeficientes()`, `metricas()`.
- Transacionais (resumos agregados, sem PII): `resumo_transacional()`, `perfil_transacional()`.
- Validação manual: `validar_demo()`.

## Citação e metadados IVET

- `ivet_info()`: metadados da metodologia IVET (versão, referência territorial, componentes).
- `citacao(objeto = "edubr" | "ivet")`: gera entrada BibTeX sugerida para citação.

## Geoespacial

- `as_sf(x, ...)` converte coluna de geometria (EWKB) em `sf` após materialização.
- `isocronas_escola()` é um stub (não implementado) com mensagem informativa.

## Convenções

- Filtros preferencialmente na consulta lazy; materialize com cuidado (`coletar(n=...)` em exploração).
- Códigos: `codigo_inep`/`co_entidade` são `integer64` em algumas fontes; `codigo_ibge` costuma ser texto — atenção em joins.
- Saídas orientadas a PT-BR em mensagens; dados numéricos seguem convenções do banco/pacote.

## Limites e evolução

Esta é uma visão resumida; a referência completa está nas páginas de ajuda (`?funcao`) e nas vignettes. Assinaturas podem evoluir entre versões — consulte `NEWS`/releases quando disponíveis.
