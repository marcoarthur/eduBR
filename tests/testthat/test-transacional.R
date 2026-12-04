test_that("resumo_transacional valida entrada", {
  expect_error(resumo_transacional(NULL, cod_inep = NULL), "codigo INEP")
  expect_error(resumo_transacional(NULL, cod_inep = "abc"), "numerico")
})
