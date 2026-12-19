# Revisão séria do uso de análises geoespaciais no eduBR (rascunho)

## 1. Contexto e objetivo desta revisão

Este documento é uma **frente de revisão** do uso de técnicas de análise geoespacial no ecossistema eduBR/EduMaps. O ponto de partida é o diagnóstico: o uso atual é **incipiente** (conversão básica de geometria e consultas de entorno), insuficiente para análises espaciais robustas em educação territorial.

Escopo coberto aqui: `eduBR` (pacote R), com menções a dependências naturais no `edumaps`/PostGIS quando relevantes ao desenho (pipeline, materializações, SRID). Não redefine políticas de dados; foca em lacunas técnicas e metodológicas.

## 2. Inventário do que existe hoje (estado atual)

### 2.1 `R/geo.R` (suporte mínimo)
- `as_sf(x, geometry = "geometry", crs = 4674, n = NULL)`: materializa um objeto `eduBR` via `coletar()`, decodifica coluna hex EWKB (`sf::st_as_sfc(..., EWKB = TRUE)`) e monta `sf::st_sf()`. CRS aplicado é o informado (`crs`, padrão 4674) sem verificação sistêmica de consistência com o que o EWKB traz.
- Linhas sem geometria viram geometrias vazias; há `message()` com contagem (19% escolas ativas Censo 2025 com coordenada ausente na fonte, com variação por contexto — citado no help).
- Não há: reprojeção explícita documentada/robusta, validação de geometrias (`st_is_valid`), correção (`st_make_valid`), tratamentos de `NA`/geometrias vazias em análises, `st_transform` end-to-end, nem funções para área em m²/km² em projeção adequada, distância, buffers, joins espaciais, overlays, vizinhança espacial ou métricas.

### 2.2 `R/ivet.R` (entorno via raios, fortemente “tabelado”)
- `ivet_socioeconomico()` / `entorno_escola()`: consulta preguiçosa `ivet_entorno` por escola/ano/raio (500, 1000, 2000 m). Retorna componentes (analfabetismo, renda média/mediana do responsável, saneamento, cobertura, setores, etc.). **Não calcula escore agregado**.
- `ivet_contexto_socioeconomico()` / `entorno_contexto()`: médias simples entre escolas da rede em município ou UF (join com `censo_escolas`). É agregação tabular condicional, **não** uma análise espacial (sem pesos espaciais, sem autocorrelação, sem efeito de vizinhança além do recorte administrativo implícito).
- `covariaveis_ivet_escola()`: junta componentes IVET (um raio) às covariáveis escolares; ainda sem operações espaciais no pacote.
- Metadados (`ivet_info()`, `citacao()`): úteis para transparência textual, não substituem documentação metodológica espacial (unidades de análise, referência territorial, incerteza).

### 2.3 Camada `ellmer` e documentação
- Tools expõem IVET/perfil/covariáveis, mas **não** há tools para: carregar geometria, fazer mapas, buffers, joins espaciais, testes de autocorrelação, nem para inspecionar qualidade geométrica. O `plans/analista-espacial.md` descreve persona/ferramentas desejadas (regressões, comparação com referências), com ressalvas causais — mas o “espacial” ali é sobretudo **atributivo via buffer/raio** já materializado, não análise geoestatística/espacial clássica.

### 2.4 Infra/curadoria conhecida (conforme repo)
- PostGIS/PostgreSQL é o stack; dados vêm de pipeline (EduMaps). Há limitações conhecidas (ex.: ausência de código de município em algumas tabelas, geometria ausente em % de escolas). O `as_sf()` assume hex EWKB SRID 4674.

## 3. Lacunas principais (o que “não existe” de forma séria)

### 3.1 Geometrias e CRS (fundação)
- **Sem política explícita de CRS**: mistura de conceitos “SRID no banco”, `crs=` em `as_sf()`, e operações futuras (distâncias/áreas) exigiriam CRS projetado adequado (UTM por fuso, ou equal-area conforme objetivo). Não há helpers como `eduBR_as_sf_4674()`, `eduBR_transform()`, nem documentação de unidades.
- **Sem validação/correção**: `st_is_valid` / `st_make_valid` não são aplicados nem reportados; geometrias inválidas podem quebrar ou distorcer análises.
- **Sem diagnóstico de cobertura espacial**: não há ferramenta que reporte % com geometria por UF/município/rede/etapa, nem mapa de pontos faltantes (útil para viés).

### 3.2 Operações espaciais básicas ausentes
- Buffers em distância geodésica/metros com CRS correto.
- Distâncias (escola–escola, escola–ponto de interesse, centroides), áreas, perímetros em unidades consistentes.
- Joins espaciais (`st_join`): associar escolas a setores censitários, bacias, zonas, áreas de risco, equipamentos (se existirem tabelas) — hoje o IVET parece vir de agregações já prontas, mas sem API reproduzível no pacote para “refazer” ou auditar com transparência.
- Clipping/overlay e agregação espacial (zonal stats) quando a fonte for grade/setor/raster vetorizado.

### 3.3 Análise espacial estatística (quase inexistente)
- **Autocorrelação espacial**: Moran’s I global/local (LISA), correlogramas espaciais para IDEB, notas, IVET, resíduos de modelos — ausentes.
- **Modelagem com dependência espacial**: SAR/SEM/SLX, GWR como exploração (com cautela), ou inclusão de efeitos espaciais em regressões já existentes (hoje `executar_regressao`/`regressao_escolas` são essencialmente modelagem “aspatial” sobre atributos). Não há integração clara entre handles de dados e matrizes de pesos espaciais.
- **Padrões pontuais / hot spots**: clusterização espacial de indicadores (Getis-Ord, KDE mapeado) não contemplada.

### 3.4 Geoestatística / interpolação (ausente)
- Kriging, IDW, ou modelos geostatísticos para superfícies (ex.: vulnerabilidade estimada) — fora do escopo atual; demanda cuidado metodológico e dados adequados.

### 3.5 Acesso e mobilidade (fora do core atual)
- Isócronas (`isocronas_escola()` é stub): requer integração com serviço de roteamento (OSRM, Valhalla, API externa) ou pré-cálculo em pipeline; implica custos, versionamento e ética de uso. Não há desenho no repo.

### 3.6 Escala, MAUP e unidades de análise
- Comparações misturando escola, raio (500/1000/2000 m, círculos vs áreas reais de setores), município e UF sem aviso explícito de **MAUP** e de **independência** (três raios por escola não são independentes). `plans/analista-espacial.md` já toca na cautela; o pacote ainda não oferece ferramentas que imponham/lembram isso de forma estruturada (ex.: validar “uma linha por escola para dado raio”, alertar ao juntar raios diferentes).

### 3.7 Qualidade, reprodutibilidade e performance
- Análises espaciais em R com `sf` podem ser pesadas; não há diretrizes de quando usar PostGIS (funções espaciais no servidor) vs materializar em R.
- Falta suíte de testes para geometria (fixtures pequenas, casos sem geom, CRS), e testes que verifiquem que operações não silenciam SRID/CRS.
- Documentação de métodos (fontes dos buffers, como IVET agrega setores, ano de referência territorial) precisa estar ligada ao código (vignettes/`man/`), não só em planos externos.

### 3.8 Integração com a camada `ellmer` (IA)
- Riscos de o modelo sugerir “mapas” ou “análises espaciais” sem ferramentas: hoje só há `as_sf()` no R “clássico”; para agentes, seria necessário definir fronteiras (ex.: só gerar código R sugerido vs tools que retornam resumos espaciais agregados). A persona analista-espacial precisa de **escopo explícito**: o que a IA pode afirmar sobre espaço vs o que exige análise fora da conversa.

## 4. Riscos e armadilhas metodológicas (não só técnicos)

1. **Ecológico/fallacy**: indicadores de entorno (raio/setor) aplicados à escola ≠ vulnerabilidade individual.
2. **Causalidade**: regressões espaciais não resolvem endogeneidade sozinha; IVET/entorno podem ser simultâneos ao IDEB em alguns desenhos.
3. **Dependência espacial**: resíduos autocorrelacionados invalidam inferência padrão em OLS se ignorados.
4. **Projeção inadequada**: áreas/distâncias em graus (EPSG:4674 lon/lat) são incorretas para métricas em metros.
5. **Dados ausentes não aleatórios**: escolas sem coordenada podem concentrar-se em certos territórios (viés espacial).

## 5. Roteiro priorizado (proposta)

### Fase 0 — Governança e documentação (curto prazo)
- Criar/atualizar um doc de **“Padrões geoespaciais eduBR”** (CRS, unidades, quando usar PostGIS vs R, tratamento de nulos).
- Definir **contratos de API** para geometria: função dedicada para trazer `sf` com validação opcional, e versão “estrita” que falha se geometria inválida ou se faltar SRID esperado.
- Aceite: equipe concorda com CRS canônico para análise (ex.: 4674 para armazenamento/visualização; reprojeção para cálculos em 5880/UTM conforme região — decisão explícita).

### Fase 1 — Fundação técnica em R (`geo.R` + helpers)
- `eduBR_validar_geometrias()` / opção em `as_sf()` para reportar inválidas e contagem de vazias por grupo (UF).
- Helpers: `eduBR_transform_crs()`, e funções para área/distância em CRS projetado com mensagem clara se estiver em graus.
- Testes: `testthat` com pequenos `sf` de exemplo (ou mocks) cobrindo vazio, inválido (se fixture), CRS.
- Critério: qualquer cálculo de área/distância documenta CRS e unidade.

### Fase 2 — Operações espaciais reprodutíveis
- Joins espaciais documentados: exemplo canônico “escolas (ponto) → município/setor” usando PostGIS ou `sf`, com performance notada.
- Buffers: `buffer_escola()`/equivalente com escolha de CRS e método (geodésico vs projetado), retornando `sf` ou métrica agregada (número de setores, área) — alinhado ao que já existe em IVET ou complementando.
- Integração com `covariaveis_ivet_escola()`: garantir que raio e referência territorial fiquem explícitos em metadados retornados.

### Fase 3 — Análise espacial estatística (núcleo)
- Pacote(s) sugeridos: `spdep` (pesos, Moran/LISA), integração opcional. Começar por **diagnósticos** (Moran global em IDEB agregado por unidade definida) antes de modelos.
- Novo módulo, ex.: `R/spatial_diag.R`: funções que recebem `sf` + variável e devolvem objetos/tibbles (estatística, p-valor, método), sem auto-interpretar causalidade no texto.
- Testes com dados sintéticos espaciais pequenos.

### Fase 4 — Modelagem espacial (avançado, opcional)
- Avaliar SAR/SEM/SLX em conjunto com `parsnip`/fórmulas do `eduBR` ou scripts reprodutíveis (vignettes). Evitar prometer “uma função mágica”; preferir receitas documentadas.

### Fase 5 — Isócronas e dados externos (se prioridade de negócio)
- Desenho: pipeline (pré-cálculo) vs on-demand; licenças e rate limits; armazenamento de resultados (tabela materializada). Implementação só após decisão de arquitetura.

### Fase 6 — Integração com `ellmer` (persona analista-espacial)
- Expandir `docs/ellmer.md` e prompts: listar **apenas** o que existe (hoje IVET + regressões + `as_sf` fora de tools?) e explicitar limites (“não há tool de mapa nem de Moran”).
- Considerar tools de **resumo espacial** (ex.: estatística descritiva por UF com flag de cobertura geométrica) antes de tools que retornam geometria em massa (custo/tokens).

## 6. Entregáveis sugeridos (checklist)

- [ ] `plans/revisao-geoespacial-eduBR.md` (este documento, revisado e aprovado)
- [ ] Issue(s) GitHub por fase (F1–F6), com labels `geo`, `spatial`
- [ ] PR F1: validação CRS + testes + docs `as_sf`
- [ ] Vignette curta: “Boas práticas geoespaciais no eduBR” (CRS, IVET vs mapa)
- [ ] Atualização de `plans/analista-espacial.md` para apontar limites atuais e roadmap

## 7. Métricas de sucesso (exemplos)

- Toda função que produz área/distância menciona CRS e unidade no `man/`.
- >=1 teste automatizado cobrindo ausência de geometria e geometria inválida em pipeline de `as_sf`.
- Existe um caminho documentado (vignette ou `analysis/`) para: `as_sf()` → reprojeção → Moran global em um indicador de exemplo (mesmo que “em desenvolvimento”, sinaliza direção).

## 8. Fora de escopo desta revisão (explícito)

- Implementar isócronas reais.
- Garantir causalidade de políticas públicas a partir de IVET.
- Substituir pipeline de cálculo de IVET sem coordenação com EduMaps/infra.

---

*Documento gerado como rascunho para discussão. Próximo passo: revisão humana, priorização de fases e abertura de issues.*
