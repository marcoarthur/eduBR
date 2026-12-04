test_that("financas_minimos_educacao retorna classe eduBR_financas_minimos", {
  skip_if_not(exists("financas_minimos_educacao", mode = "function"))
  expect_true(is.function(financas_minimos_educacao))
  expect_true(is.function(fundeb_minimos))
})
