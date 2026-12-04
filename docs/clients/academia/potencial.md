# Potencial para pesquisa academica (P4)

## O que o eduBR oferece

O `eduBR` e um pacote R de alto nivel sobre a base publica do EduMaps (PostgreSQL/PostGIS), com acesso preguiçoso (dbplyr), objetos de dominio (escola, municipio, IDEB, IVET, etc.) e funcoes para analises reproduciveis.

## Casos de uso tipicos

- Comparacao de escolas e territorios (municipio/UF/regiao) com dados do Censo Escolar e IDEB.
- Analises do entorno escolar via componentes IVET (`ivet_socioeconomico()`, `entorno_escola()`), com citacao da metodologia via `citacao("ivet")`.
- Resumos institucionais agregados, sem dados pessoais, via `resumo_transacional()` / `perfil_transacional()`.
- Construcao de bases para modelagem (features, covariaveis) e regressões declarativas (`especificar_regressao()` / `executar_regressao()`).

## Como citar

Use `citacao("edubr")` e, quando aplicavel, `citacao("ivet")` para obter entradas BibTeX sugeridas. Ajuste autor/ano e versao conforme o uso.

## Limitações e cuidados

- Dados territoriais do IVET referem-se a setores do Censo 2022; o ano escolar é o do cadastro (ex.: 2025) — não confundir referências temporais.
- Resultados são associativos; evitar linguagem causal sem desenho apropriado.
- Acesso a dados requer conexão a uma instância PostgreSQL com o schema do EduMaps (serviço configurado via `~/.pg_service.conf`).

## Contato

Projeto EduMaps (ver repositório do pacote para canais de contato).
