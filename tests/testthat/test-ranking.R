test_that("ranking_escola valida argumentos", {
  expect_error(
    ranking_escola(NULL, municipio = NULL, ano = 2023, etapa = "fundamental_i"),
    "municipio"
  )
  expect_error(
    ranking_escola(NULL, municipio = "2300903", ano = 2023, etapa = "invalida"),
    "etapa"
  )
  expect_error(
    ranking_escola(NULL, municipio = "2300903", ano = 2023,
                   etapa = "fundamental_i", rede = "Invalida"),
    "rede"
  )
})
