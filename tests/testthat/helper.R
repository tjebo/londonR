toy_areas <- function(codes = c("A", "B", "C"), col = "lad26cd") {
  sq <- function(i) sf::st_polygon(list(rbind(
    c(i, 0), c(i + 1, 0), c(i + 1, 1), c(i, 1), c(i, 0)
  ) * 1000 + 530000 - 350000 * rep(0:1, each = 5)))
  d <- data.frame(codes, name = paste("Area", codes))
  names(d)[1] <- col
  sf::st_sf(d, geometry = sf::st_sfc(lapply(seq_along(codes), sq), crs = 27700))
}

# Puts made-up squares with the real borough codes in a temporary cache, so maps
# can be tested offline.
local_toy_boroughs <- function(env = parent.frame()) {
  dir <- withr::local_tempdir(.local_envir = env)
  withr::local_options(londonR.cache_dir = dir, .local_envir = env)
  saveRDS(toy_areas(names(area_names$lad26cd)), file.path(dir, "londonR-boundaries-borough-2026.rds"))
}

# A made-up census: in every LSOA, 10 residents in each age band.
local_toy_census <- function(env = parent.frame()) {
  local_toy_boroughs(env)
  low <- seq(0, 85, 5)
  band <- c("Aged 4 years and under", sprintf("Aged %d to %d years", low[2:17], low[2:17] + 4),
            "Aged 85 years and over")
  x <- expand.grid(category = band, lsoa21cd = names(area_names$lsoa21cd), stringsAsFactors = FALSE)
  x <- data.frame(x[2:1], n = 10, total = 180, fine = TRUE, broad = TRUE)
  saveRDS(x, file.path(london_cache_dir(), "londonR-census-ts007a.rds"))
}
