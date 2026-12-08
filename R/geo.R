# R/geo.R
#
# Suporte geoespacial: converte a coluna `geometry` (hex EWKB, SRID 4674)
# em geometria `sf`. A materialização respeita os filtros lazy do objeto;
# a conversão (vetorizada, pelo próprio `sf`) roda em R após o `collect`.

#' Objeto eduBR como `sf`
#'
#' Materializa um objeto [eduBR] e converte a coluna de geometria (hex EWKB,
#' SRID 4674 — SIRGAS 2000) em geometria `sf`, permitindo mapas com
#' `ggplot2::geom_sf()` e companhia. Linhas sem geometria (`NA`) viram
#' geometrias vazias (as linhas são mantidas). Por padrão, geometrias
#' inválidas geram `warning()` com contagem; use `validar = "erro"` para
#' interromper ou `validar = "ignorar"` para só avisar via contagem.
#'
#' Nas escolas ([escolas()]), a falta de geometria vem da fonte: cerca de
#' 19% das escolas ativas do Censo Escolar 2025 não têm coordenada (24% na
#' zona rural; 65% no AC).
#'
#' @param x Um objeto `eduBR` com coluna de geometria.
#' @param geometry Nome da coluna de geometria (padrão `"geometry"`).
#' @param crs CRS aplicado (padrão `4674`, lido do EWKB quando presente).
#' @param n Opcional: número máximo de linhas a materializar (`LIMIT`).
#' @param validar Como tratar geometrias inválidas (não vazias): `"aviso"`
#'   (padrão), `"erro"`, ou `"ignorar"`.
#' @param remover_invalido Se `TRUE` (padrão `FALSE`), remove linhas com
#'   geometria inválida (não vazia) após validação.
#'
#' @return Um `sf` (`data.frame` com coluna `sfc` ativa).
#'
#' @examples
#' \dontrun{
#' con <- conecta()
#' mapa <- as_sf(escolas(con, uf = "AC"))
#' ggplot2::ggplot(mapa) + ggplot2::geom_sf()
#' }
#'
#' @export
as_sf <- function(x, geometry = "geometry", crs = 4674, n = NULL,
                  validar = c("aviso", "erro", "ignorar"),
                  remover_invalido = FALSE) {
  UseMethod("as_sf")
}

# Indireção para permitir teste sem banco e sem o pacote `sf`.
eduBR_tem_sf <- function() {
  requireNamespace("sf", quietly = TRUE)
}

#' @export
as_sf.eduBR <- function(x, geometry = "geometry", crs = 4674, n = NULL,
                        validar = c("aviso", "erro", "ignorar"),
                        remover_invalido = FALSE) {
  if (!eduBR_tem_sf()) {
    stop(
      "as_sf() exige o pacote `sf` (instale com install.packages(\"sf\")).",
      call. = FALSE
    )
  }
  validar <- match.arg(validar)
  df <- tibble::as_tibble(coletar(x, n = n, avisar = FALSE))
  if (!geometry %in% names(df)) {
    stop(
      sprintf("coluna de geometria inexistente: '%s'.", geometry),
      call. = FALSE
    )
  }
  hex <- as.character(df[[geometry]])
  ok <- !is.na(hex) & nzchar(hex)
  geoms <- rep(list(sf::st_geometrycollection()), length(hex))
  if (any(ok)) {
    geoms[ok] <- as.list(
      sf::st_as_sfc(structure(hex[ok], class = "WKB"), EWKB = TRUE)
    )
  }
  sfc <- sf::st_sfc(geoms, crs = crs)
  vazias <- sum(!ok)
  if (vazias > 0L) {
    message(sprintf(
      "as_sf(): %d de %d linhas sem geometria (sem coordenada na fonte).",
      vazias, length(ok)
    ))
  }
  if (validar != "ignorar" || remover_invalido) {
    eh_vazia <- sf::st_is_empty(sfc)
    inv <- !eh_vazia & !sf::st_is_valid(sfc)
    n_inv <- sum(inv, na.rm = TRUE)
    if (n_inv > 0L) {
      msg <- sprintf(
        "as_sf(): %d de %d geometrias nao vazias sao invalidas (use sf::st_make_valid() se apropriado).",
        n_inv, sum(!eh_vazia)
      )
      if (remover_invalido) {
        keep <- !inv
        df <- df[keep, , drop = FALSE]
        sfc <- sfc[keep]
        message(paste0(msg, " Removidas ", n_inv, " linha(s)."))
      } else if (validar == "erro") {
        stop(msg, call. = FALSE)
      } else {
        warning(msg, call. = FALSE)
      }
    }
  }
  sf::st_sf(cbind(df[setdiff(names(df), geometry), , drop = FALSE],
                   .geom_tmp = sfc), sf_column_name = ".geom_tmp")
}

#' Reprojetar um objeto `sf` do eduBR
#'
#' Envolve `sf::st_transform()` com checagem de pacote e mensagem clara
#' sobre unidades (graus vs metros) quando relevante.
#'
#' @param x Um `sf`.
#' @param crs EPSG ou código CRS aceito por `sf`.
#' @return Um `sf` reprojetado.
#' @export
eduBR_transform <- function(x, crs) {
  if (!eduBR_tem_sf()) {
    stop("eduBR_transform() exige o pacote `sf`.", call. = FALSE)
  }
  if (!inherits(x, "sf")) {
    stop("`x` deve ser um objeto `sf` (use as_sf() primeiro).", call. = FALSE)
  }
  sf::st_transform(x, crs)
}

#' Área em unidades do CRS (com aviso para graus)
#'
#' Calcula área com `sf::st_area()`. Se o CRS for geográfico (graus),
#' emite `warning()` recomendando reprojeção para CRS projetado em metros.
#'
#' @param x Um `sf` ou `sfc`.
#' @return Objeto `units` de área.
#' @export
eduBR_area <- function(x) {
  if (!eduBR_tem_sf()) {
    stop("eduBR_area() exige o pacote `sf`.", call. = FALSE)
  }
  geom <- if (inherits(x, "sf")) sf::st_geometry(x) else x
  if (is.na(sf::st_crs(geom))) {
    warning("CRS ausente; area pode estar em unidades indefinidas.", call. = FALSE)
  } else if (isTRUE(sf::st_is_longlat(geom))) {
    warning(
      paste0(
        "CRS geografico (graus). Areas em unidades de graus^2 nao sao ",
        "interpretaveis em m2/km2; reprojete com eduBR_transform() para ",
        "um CRS projetado (ex.: UTM/SIRGAS 2000 em metros)."
      ),
      call. = FALSE
    )
  }
  sf::st_area(geom)
}

#' Distância entre geometrias (com aviso para graus)
#'
#' Calcula distância com `sf::st_distance()`. Se o CRS for geográfico,
#' emite `warning()` recomendando reprojeção.
#'
#' @param x,y Objetos `sf` ou `sfc`.
#' @param ... Passado a `sf::st_distance()`.
#' @return Matriz/objeto `units` de distância.
#' @export
eduBR_distancia <- function(x, y = x, ...) {
  if (!eduBR_tem_sf()) {
    stop("eduBR_distancia() exige o pacote `sf`.", call. = FALSE)
  }
  geomx <- if (inherits(x, "sf")) sf::st_geometry(x) else x
  if (!is.na(sf::st_crs(geomx)) && isTRUE(sf::st_is_longlat(geomx))) {
    warning(
      paste0(
        "CRS geografico (graus). Distancias em graus nao sao metros; ",
        "reprojete com eduBR_transform() para um CRS projetado."
      ),
      call. = FALSE
    )
  }
  sf::st_distance(x, y, ...)
}

#' Isocronas de acesso a escola (em desenvolvimento)
#'
#' Funcionalidade de isocronas (areas de alcance por tempo/modo de deslocamento)
#' ainda nao esta disponivel nesta versao do eduBR.
#'
#' @param ... Ignorado.
#' @return Nao retorna; sempre interrompe com erro informativo.
#' @seealso [as_sf()], [entorno_escola()]
#' @export
isocronas_escola <- function(...) {
  stop(
    paste0(
      "isocronas_escola() ainda nao esta implementada no eduBR. ",
      "Consulte o roadmap do projeto (Ciclo 2, B3) ou abra uma issue para acompanhar."
    ),
    call. = FALSE
  )
}
