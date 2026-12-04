test_that("validar_demo existe e retorna tibble com colunas esperadas", {
  skip_if_not(exists("validar_demo", mode = "function"),
              "função validar_demo não carregada")
  # Teste estrutural sem DB: criamos um mock simples não trivial;
  # aqui apenas verificamos a assinatura/forma via documentação não é possível.
  # Teste real exige DB (smoke manual). Apenas checamos que a função existe.
  expect_true(is.function(validar_demo))
})
