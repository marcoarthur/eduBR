# Operações espaciais reprodutíveis (F2)

## Joins espaciais: escolas (pontos) → municípios/setores

### Opção A — PostGIS (recomendado para volumes grandes)

Exemplo conceitual (ajuste nomes de tabelas conforme schema real):

```sql
-- Exemplo: associar escolas (clean.escolas, geometry) a municípios (limites)
SELECT e.co_entidade, e.sg_uf, m.cd_mun, m.nm_mun
FROM clean.escolas e
JOIN limites.municipios_2022 m
  ON ST_Intersects(e.geometry, m.geom)
WHERE e.tp_situacao_funcionamento = 1
LIMIT 1000;
```

Notas:
- Garanta o mesmo SRID (4674) ou use `ST_Transform` de forma explícita.
- Para pontos exatamente na borda, o resultado depende da precisão/topologia; prefira `ST_Contains`/`ST_Intersects` conforme o caso.
- Performance: índices espaciais (`GIST`) são essenciais no banco.

### Opção B — R com `sf` (exploração / amostras)

```r
library(eduBR)
con <- conecta()

# Materialize um recorte pequeno
esc <- as_sf(escolas(con, uf = "AC"), n = 500)

# Carregue limites (ex.: arquivo local ou tabela já trazida como sf)
# muni <- sf::st_read("municipios_4674.gpkg")
# muni <- sf::st_transform(muni, sf::st_crs(esc))
# join <- sf::st_join(esc, muni[, c("cd_mun", "nm_mun")], join = sf::st_intersects)
```

Notas de performance:
- `as_sf()` materializa tudo o que o `collect()` traz; use filtros (`uf`, `n`) antes.
- Operações espaciais em R escalam pior que PostGIS para milhões de linhas; para análises pesadas, prefira materializar agregados no banco.

## Buffers e IVET

- Os raios de influência (500/1000/2000 m) e componentes socioeconômicos já vêm materializados em `ivet_entorno` (ver `R/ivet.R`, `ivet_socioeconomico()`, `covariaveis_ivet_escola()`).
- Buffers “na unha” em `sf` exigem CRS projetado em metros (ver `docs/geoespacial.md`). Não há helper `buffer_escola()` estável ainda; se necessário, documente o CRS usado e a metodologia (buffer circular em planta vs geodésico).

## Referências rápidas

- `as_sf()`, `eduBR_transform()`, `eduBR_area()`, `eduBR_distancia()` em `R/geo.R`.
- Padrões gerais: `docs/geoespacial.md`.
