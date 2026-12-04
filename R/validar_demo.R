# Validação manual de prontidão da demo (teste de fumaça).

#' Validação manual de fontes para demo
#'
#' Executa checagens leves em fontes críticas do banco e retorna um resumo
#' em formato tabular. Uso **manual** (não faz parte da suíte de CI).
#'
#' @param con Conexão criada por [conecta()].
#' @return Um `tibble` com colunas `fonte`, `status` (`ok`, `vazio` ou
#'   `indisponivel`), `detalhe` e `mensagem`.
#' @export
validar_demo <- function(con) {
  checar <- function(nome, expr) {
    tryCatch(
      {
        n <- expr()
        if (length(n) == 0L || is.na(n) || n < 0) {
          list(status = "indisponivel", detalhe = NA_integer_,
               mensagem = "Resultado inesperado na contagem.")
        } else if (n == 0L) {
          list(status = "vazio", detalhe = 0L,
               mensagem = paste0("Sem linhas em ", nome, "."))
        } else {
          n_int <- suppressWarnings(as.integer(n))
          list(status = "ok", detalhe = n_int,
               mensagem = paste0("OK: ", format(n_int, big.mark = ".", decimal.mark = ","), " linhas."))
        }
      },
      error = function(e) {
        list(status = "indisponivel", detalhe = NA_integer_,
             mensagem = paste0("Falha ao consultar ", nome, "."))
      }
    )
  }

  linhas <- list()

  # 1) analytics.ranking_escola
  r1 <- checar("analytics.ranking_escola", function() {
    res <- dplyr::collect(dplyr::summarise(eduBR_tbl(con, "indicadores"), n = dplyr::n()))
    res$n[[1]]
  })
  linhas[[length(linhas) + 1L]] <- data.frame(
    fonte = "analytics.ranking_escola",
    status = r1$status,
    detalhe = if (is.na(r1$detalhe)) NA_integer_ else as.integer(r1$detalhe),
    mensagem = r1$mensagem,
    stringsAsFactors = FALSE
  )

  # 2) referência: analytics.escola_features
  r2 <- checar("analytics.escola_features", function() {
    res <- dplyr::collect(dplyr::summarise(eduBR_tbl(con, "escola_features"), n = dplyr::n()))
    res$n[[1]]
  })
  linhas[[length(linhas) + 1L]] <- data.frame(
    fonte = "analytics.escola_features",
    status = r2$status,
    detalhe = if (is.na(r2$detalhe)) NA_integer_ else as.integer(r2$detalhe),
    mensagem = r2$mensagem,
    stringsAsFactors = FALSE
  )

  out <- do.call(rbind, linhas)
  tibble::as_tibble(out)
}
