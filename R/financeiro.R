# Funcoes de acesso a dados financeiros (SICONFI).

#' Minimos constitucionais de educacao (SICONFI)
#'
#' Consulta preguiçosa os mínimos de educação do SICONFI
#' (`clean.siconfi_minimos_educacao`). Filtre por município (código IBGE no
#' campo `ente`, esfera M), exercício, indicador etc.
#'
#' @param con Conexao criada por [conecta()].
#' @param municipio Codigo(s) IBGE de municipio (opcional; filtra `ente`).
#' @param exercicio Ano(s) de exercicio (opcional).
#' @param indicador Indicador(es): `mde`, `fundeb_70`, `vaat_infantil`,
#'   `vaat_capital` (opcional).
#' @return Objeto lazy de classe `eduBR_financas_minimos`.
#' @export
financas_minimos_educacao <- function(con, municipio = NULL, exercicio = NULL,
                                      indicador = NULL) {
  tb <- eduBR_tbl(con, "siconfi_minimos_educacao")
  if (!is.null(municipio)) {
    tb <- dplyr::filter(tb, .data$ente %in% .env$municipio)
  }
  if (!is.null(exercicio)) {
    tb <- dplyr::filter(tb, .data$exercicio %in% .env$exercicio)
  }
  if (!is.null(indicador)) {
    tb <- dplyr::filter(tb, .data$indicador %in% .env$indicador)
  }
  new_eduBR(tb, "eduBR_financas_minimos", con, list(
    descricao = "Minimos constitucionais de educacao (SICONFI)"
  ))
}

#' Atalho para indicadores FUNDEB 70% (minimos)
#'
#' Filtra `financas_minimos_educacao()` para `indicador = "fundeb_70"`.
#'
#' @inheritParams financas_minimos_educacao
#' @return Objeto lazy de classe `eduBR_financas_minimos`.
#' @export
fundeb_minimos <- function(con, municipio = NULL, exercicio = NULL) {
  financas_minimos_educacao(con, municipio = municipio,
                            exercicio = exercicio, indicador = "fundeb_70")
}

#' @export
print.eduBR_financas_minimos <- function(x, n = 5L, ...) {
  cat(sprintf("<%s>", class(x)[1]))
  if (!is.null(x$meta$descricao)) {
    cat(" ", x$meta$descricao, sep = "")
  }
  cat("\n")
  cat(sprintf("%d colunas\n", length(colnames(x$tbl))))
  vazio <- FALSE
  if (is.numeric(n) && length(n) == 1L && !is.na(n) && n >= 1) {
    previa <- tryCatch(coletar(x, n = n), error = function(e) NULL)
    if (is.null(previa)) {
      cat("Previa indisponivel: nao foi possivel consultar o banco.\n")
    } else if (nrow(previa) == 0L) {
      cat("Nenhum registro encontrado para os filtros informados.\n")
      vazio <- TRUE
    } else {
      cat(sprintf("Previa (%d %s):\n", nrow(previa),
                  if (nrow(previa) == 1L) "linha" else "linhas"))
      eduBR_imprimir_previa(eduBR_previa(previa))
    }
  }
  if (eduBR_lazy(x$tbl) && !vazio) {
    cat("Dados ainda no banco: use coletar(x, n = ...) ou as_tibble(x) para baixar.\n")
  }
  invisible(x)
}
