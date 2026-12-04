# Rankings de escolas (analytics.ranking_escola).

eduBR_etapas_ranking <- function() {
  c("fundamental_i", "fundamental_ii", "ensino_medio")
}

eduBR_indicador_ranking_etapa <- function(etapa) {
  mapa <- c(
    fundamental_i = "ideb_anos_iniciais",
    fundamental_ii = "ideb_anos_finais",
    ensino_medio = "ideb_ensino_medio"
  )
  if (!is.character(etapa) || length(etapa) != 1L || is.na(etapa) ||
      !etapa %in% names(mapa)) {
    stop(
      "`etapa` deve ser uma das: ",
      paste(eduBR_etapas_ranking(), collapse = ", "), ".",
      call. = FALSE
    )
  }
  unname(mapa[[etapa]])
}

eduBR_rede_ranking <- function(rede) {
  if (is.null(rede)) {
    return(NULL)
  }
  if (!is.character(rede) || length(rede) != 1L || is.na(rede)) {
    stop("`rede` deve ser texto (ex.: \"Municipal\", \"Estadual\", \"Privada\").",
         call. = FALSE)
  }
  chave <- tolower(trimws(rede))
  mapa <- c(
    municipal = "municipal",
    estadual = "estadual",
    privada = "privada",
    todas = "todas",
    publica = "todas",
    "p\u00fablica" = "todas"
  )
  if (!chave %in% names(mapa)) {
    stop(
      "`rede` deve ser Municipal, Estadual, Privada, P\u00fablica ou Todas.",
      call. = FALSE
    )
  }
  unname(mapa[[chave]])
}

#' Ranking de escolas por munic\u00edpio, etapa, rede e ano
#'
#' Consulta pregui\u00e7osa os rankings de `analytics.ranking_escola` para escolas
#' de um munic\u00edpio, filtrando por etapa, rede e ano. A etapa mapeia para um
#' indicador padr\u00e3o (ex.: Fundamental I -> `ideb_anos_iniciais`), que pode
#' ser sobrescrito por `indicador`.
#'
#' @param con Conex\u00e3o criada por [conecta()].
#' @param municipio C\u00f3digo IBGE do munic\u00edpio (7 d\u00edgitos) ou vetor de c\u00f3digos.
#' @param ano Ano do ranking.
#' @param etapa Etapa: `fundamental_i`, `fundamental_ii` ou `ensino_medio`.
#' @param rede Rede: `Municipal`, `Estadual`, `Privada`, `P\u00fablica` ou `Todas`.
#' @param indicador Identificador do indicador em `ranking_escola` (opcional;
#'   padr\u00e3o definido pela `etapa`).
#' @param top N\u00famero m\u00e1ximo de linhas a retornar na consulta (opcional).
#' @return Objeto lazy de classe `eduBR_ranking`.
#' @export
ranking_escola <- function(con, municipio, ano, etapa, rede = "Municipal",
                           indicador = NULL, top = NULL) {
  if (is.null(municipio) || length(municipio) == 0L) {
    stop("`municipio` deve ser informado.", call. = FALSE)
  }
  if (is.numeric(ano) && length(ano) == 1L && !is.na(ano) &&
      ano == round(ano)) {
    ano <- as.integer(ano)
  }
  if (!is.numeric(ano) && !is.integer(ano) && !is.character(ano)) {
    stop("`ano` deve ser um ano inteiro.", call. = FALSE)
  }
  if (is.character(ano)) {
    ano <- suppressWarnings(as.integer(ano))
  }
  if (length(ano) != 1L || is.na(ano)) {
    stop("`ano` deve ser um ano inteiro.", call. = FALSE)
  }

  rede_tbl <- eduBR_rede_ranking(rede)
  ind <- if (is.null(indicador)) {
    eduBR_indicador_ranking_etapa(etapa)
  } else {
    if (!is.character(indicador) || length(indicador) != 1L || is.na(indicador)) {
      stop("`indicador` deve ser texto ou NULL.", call. = FALSE)
    }
    indicador
  }

  tb_rank <- eduBR_tbl(con, "indicadores") |>
    dplyr::filter(.data$ano == .env$ano,
                  .data$indicador_id == .env$ind)
  if (!is.null(rede_tbl)) {
    tb_rank <- dplyr::filter(tb_rank, .data$rede == .env$rede_tbl)
  }
  if (!is.null(top)) {
    if (!is.numeric(top) || length(top) != 1L || is.na(top) || top < 1) {
      stop("`top` deve ser um inteiro positivo ou NULL.", call. = FALSE)
    }
    tb_rank <- dplyr::slice_head(tb_rank, n = as.integer(top))
  }

  # Filtrar por municipio via join com censo_escolas
  escolas <- eduBR_tbl(con, "censo_escolas") |>
    dplyr::filter(.data$co_municipio %in% .env$municipio) |>
    dplyr::select("co_entidade", "co_municipio", "no_municipio", "sg_uf",
                  "no_entidade", "tp_dependencia")
  tb <- dplyr::inner_join(tb_rank,
                          escolas,
                          by = c("id_escola" = "co_entidade"))

  new_eduBR(tb, "eduBR_ranking", con, list(
    descricao = sprintf("Ranking de escolas (%s, %s, %s)", ind, rede, ano),
    ano = ano,
    etapa = etapa,
    rede = rede,
    municipio = as.character(municipio),
    indicador = ind
  ))
}

#' @export
print.eduBR_ranking <- function(x, n = 5L, ...) {
  cat(sprintf("<%s>", class(x)[1]))
  if (!is.null(x$meta$descricao)) {
    cat(" ", x$meta$descricao, sep = "")
  }
  cat("\n")
  if (!is.null(x$meta$municipio)) {
    cat("Munic\u00edpio(s): ", paste(x$meta$municipio, collapse = ", "), "\n", sep = "")
  }
  if (!is.null(x$meta$etapa)) {
    cat("Etapa: ", x$meta$etapa, "\n", sep = "")
  }
  if (!is.null(x$meta$rede)) {
    cat("Rede: ", x$meta$rede, "\n", sep = "")
  }
  if (!is.null(x$meta$ano)) {
    cat("Ano: ", x$meta$ano, "\n", sep = "")
  }
  if (!is.null(x$meta$indicador)) {
    cat("Indicador: ", x$meta$indicador, "\n", sep = "")
  }
  cat(sprintf("%d colunas\n", length(colnames(x$tbl))))

  vazio <- FALSE
  if (is.numeric(n) && length(n) == 1L && !is.na(n) && n >= 1) {
    previa <- tryCatch(coletar(x, n = n), error = function(e) NULL)
    if (is.null(previa)) {
      cat("Pr\u00e9via indispon\u00edvel: n\u00e3o foi poss\u00edvel consultar o banco.\n")
    } else if (nrow(previa) == 0L) {
      cat("Nenhum registro encontrado para os filtros informados (ou analytics.ranking_escola sem dados para este recorte).\n")
      vazio <- TRUE
    } else {
      cat(sprintf(
        "Pr\u00e9via (%d %s):\n", nrow(previa),
        if (nrow(previa) == 1L) "linha" else "linhas"
      ))
      eduBR_imprimir_previa(eduBR_previa(previa))
    }
  }
  if (eduBR_lazy(x$tbl) && !vazio) {
    cat("Dados ainda no banco: use coletar(x, n = ...) ou as_tibble(x) para baixar.\n")
  }
  invisible(x)
}
