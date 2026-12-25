toy_areas <- function(codes = c("A", "B", "C"), col = "lad26cd") {
  sq <- function(i) sf::st_polygon(list(rbind(
    c(i, 0), c(i + 1, 0), c(i + 1, 1), c(i, 1), c(i, 0)
  ) * 1000 + 530000 - 350000 * rep(0:1, each = 5)))
  d <- data.frame(codes, name = paste("Area", codes))
  names(d)[1] <- col
  sf::st_sf(d, geometry = sf::st_sfc(lapply(seq_along(codes), sq), crs = 27700))
}
