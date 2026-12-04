# Dados transacionais da escola (resumos agregados, sem PII).

#' Resumo transacional da escola (agregado, sem dados pessoais)
#'
#' Retorna contagens agregadas de registros transacionais vinculados a uma
#' escola (`cod_inep`), sem expor dados pessoais (nomes, emails, telefones,
#' conteudos de pautas/atas). Uso voltado a acompanhamento institucional.
#'
#' @param con Conexao criada por [conecta()].
#' @param cod_inep Codigo INEP da escola (8 digitos).
#' @return Objeto de classe `eduBR_transacional_resumo` (tibble com uma linha).
#' @export
resumo_transacional <- function(con, cod_inep) {
  if (is.numeric(cod_inep) && length(cod_inep) == 1L && !is.na(cod_inep)) {
    cod_inep_chr <- as.character(cod_inep)
    cod_inep_num <- as.numeric(cod_inep)
  } else if (is.character(cod_inep) && length(cod_inep) == 1L && !is.na(cod_inep)) {
    cod_inep_chr <- cod_inep
    cod_inep_num <- suppressWarnings(as.numeric(cod_inep))
  } else {
    stop("`cod_inep` deve ser um codigo INEP valido.", call. = FALSE)
  }
  if (is.na(cod_inep_num)) {
    stop("`cod_inep` deve ser numerico.", call. = FALSE)
  }

  tbl_gestores <- dplyr::tbl(con, dbplyr::in_schema("clean", "gestores"))
  tbl_contatos <- dplyr::tbl(con, dbplyr::in_schema("clean", "contatos"))
  tbl_reunioes <- dplyr::tbl(con, dbplyr::in_schema("clean", "reunioes"))
  tbl_inventario <- dplyr::tbl(con, dbplyr::in_schema("clean", "inventario_itens"))

  n_gestores <- tryCatch(
    as.integer(dplyr::collect(dplyr::count(
      dplyr::filter(tbl_gestores, .data$cod_inep == .env$cod_inep_num)
    ))$n),
    error = function(e) NA_integer_
  )
  n_contatos <- tryCatch(
    as.integer(dplyr::collect(dplyr::count(
      dplyr::filter(tbl_contatos, .data$cod_inep == .env$cod_inep_num)
    ))$n),
    error = function(e) NA_integer_
  )
  n_reunioes <- tryCatch(
    as.integer(dplyr::collect(dplyr::count(
      dplyr::filter(tbl_reunioes, .data$cod_inep == .env$cod_inep_num)
    ))$n),
    error = function(e) NA_integer_
  )
  n_inventario <- tryCatch(
    as.integer(dplyr::collect(dplyr::count(
      dplyr::filter(tbl_inventario, .data$cod_inep == .env$cod_inep_num)
    ))$n),
    error = function(e) NA_integer_
  )

  reunioes_status <- tryCatch({
    tb <- tbl_reunioes |>
      dplyr::filter(.data$cod_inep == .env$cod_inep_num) |>
      dplyr::group_by(.data$status) |>
      dplyr::summarise(n = dplyr::n(), .groups = "drop") |>
      dplyr::collect()
    if (nrow(tb) == 0) "" else paste(paste0(tb$status, "=", tb$n), collapse = "; ")
  }, error = function(e) NA_character_)

  out <- tibble::tibble(
    cod_inep = cod_inep_chr,
    gestores = n_gestores,
    contatos = n_contatos,
    reunioes_total = n_reunioes,
    reunioes_por_status = reunioes_status,
    inventario_itens = n_inventario
  )
  structure(list(data = out, meta = list(cod_inep = cod_inep_chr)), class = "eduBR_transacional_resumo")
}

#' @export
print.eduBR_transacional_resumo <- function(x, ...) {
  cat("<Resumo transacional (sem dados pessoais)>\n")
  cat("Escola (cod_inep): ", x$meta$cod_inep, "\n", sep = "")
  d <- x$data
  cat("Gestores vinculados (contagem): ", d$gestores, "\n", sep = "")
  cat("Contatos (contagem): ", d$contatos, "\n", sep = "")
  cat("Reunioes (total): ", d$reunioes_total, "\n", sep = "")
  if (!is.na(d$reunioes_por_status) && nzchar(d$reunioes_por_status)) {
    cat("  por status: ", d$reunioes_por_status, "\n", sep = "")
  }
  cat("Itens de inventario (contagem): ", d$inventario_itens, "\n", sep = "")
  invisible(x)
}

#' Perfil transacional da escola (alias seguro)
#'
#' Alias de [resumo_transacional()] para manter nomenclatura de perfil.
#' Retorna apenas contagens agregadas, sem dados pessoais.
#'
#' @inheritParams resumo_transacional
#' @return Objeto de classe `eduBR_transacional_resumo`.
#' @seealso [resumo_transacional()]
#' @export
perfil_transacional <- resumo_transacional
