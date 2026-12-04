# Stubs para fases 2–5 (saude, risco, mobilidade etc.) ainda nao ingeridas.

.eduBR_stub_fonte_nao_disponivel <- function(nome, issue = "156") {
  stop(
    paste0(
      nome, " ainda nao esta disponivel no eduBR: fontes de dados desta fase ",
      "ainda nao foram ingeridas. Acompanhe em https://github.com/marcoarthur/eduBR/issues/",
      issue, " (e issues relacionadas no roadmap)."
    ),
    call. = FALSE
  )
}

#' Dados de saude do entorno (nao implementado)
#'
#' Esta funcao e um marcador de API para fases futuras (CNES/DATASUS no entorno).
#' No momento, as fontes ainda nao estao ingeridas no banco.
#'
#' @param ... Ignorado.
#' @return Nunca retorna; interrompe com erro informativo.
#' @export
saude_entorno <- function(...) {
  .eduBR_stub_fonte_nao_disponivel("saude_entorno()", issue = "156")
}

#' Risco climatico / exposicao a desastres (nao implementado)
#'
#' Marcador de API para camadas de risco climatico e exposicao a desastres.
#' Fontes ainda nao ingeridas.
#'
#' @param ... Ignorado.
#' @return Nunca retorna; interrompe com erro informativo.
#' @export
risco_climatico <- function(...) {
  .eduBR_stub_fonte_nao_disponivel("risco_climatico()", issue = "156")
}

#' Dados CNES do entorno (nao implementado)
#'
#' Marcador de API para unidades de saude no entorno escolar (CNES).
#' Fontes ainda nao ingeridas.
#'
#' @param ... Ignorado.
#' @return Nunca retorna; interrompe com erro informativo.
#' @export
cnes_entorno <- function(...) {
  .eduBR_stub_fonte_nao_disponivel("cnes_entorno()", issue = "156")
}
