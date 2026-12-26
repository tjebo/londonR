test_that("the cache is reused, refreshed and cleared safely", {
  dir <- withr::local_tempdir()
  withr::local_options(londonR.cache_dir = dir)
  other <- file.path(dir, "mine.rds")
  saveRDS(1, other)
  n <- 0
  build <- function() n <<- n + 1
  expect_equal(cached("x", build), 1)
  expect_equal(cached("x", build), 1)
  expect_equal(cached("x", build, refresh = TRUE), 2)
  expect_message(london_cache_clear(), "Deleted 1 ")
  expect_equal(list.files(dir), "mine.rds")
})

test_that("unknown years are refused", {
  expect_error(london_boundaries("lsoa", 1999), "Available")
})

test_that("every source downloads and matches the postcode lookup", {
  skip_on_cran()
  skip_if(Sys.getenv("LONDONR_ONLINE_TESTS") != "true", "Online tests are off")
  src <- boundary_sources()
  for (i in seq_len(nrow(src))) {
    b <- suppressMessages(london_boundaries(src$geography[i], src$year[i]))
    expect_equal(nrow(b), src$n[i])
    # One Bromley postcode was outside London in 2011.
    known <- c("E01024452", "E02005094", NA)
    codes <- setdiff(london_postcodes[[src$code[i]]], known)
    expect_equal(setdiff(codes, b[[src$code[i]]]), character())
  }
})

test_that("census topics download and add up", {
  skip_on_cran()
  skip_if(Sys.getenv("LONDONR_ONLINE_TESTS") != "true", "Online tests are off")
  # One flat table, one with groups, and one with groups inside groups.
  for (topic in c("age", "ethnicity", "work")) {
    for (detail in c(TRUE, FALSE)) {
      x <- suppressMessages(london_census(topic, "borough", detail = detail))
      expect_equal(length(unique(x$lad26cd)), 33)
      expect_equal(as.vector(tapply(x$percent, x$lad26cd, sum)), rep(100, 33), tolerance = 1e-3)
    }
  }
  # London had 8.8 million residents in the 2021 census.
  expect_equal(sum(london_census("age", "borough")$n), 8799728, tolerance = 1e-4)
})

test_that("deprivation data is included for every year", {
  all <- list("2025" = london_imd_2025, "2019" = london_imd_2019, "2015" = london_imd_2015)
  src <- imd_sources()
  for (i in seq_len(nrow(src))) {
    d <- all[[as.character(src$year[i])]]
    expect_equal(names(d)[1], src$code[i])
    expect_equal(dim(d), c(src$n[i], 31))
    expect_false(anyNA(d))
    expect_setequal(d$imd_decile, 1:10)
    codes <- setdiff(london_postcodes[[src$code[i]]], "E01024452")
    expect_equal(setdiff(codes, d[[1]]), character())
  }
})

test_that("outdated files are removed, everything else is kept", {
  dir <- withr::local_tempdir()
  withr::local_options(londonR.cache_dir = dir)
  keep <- c("londonR-boundaries-lsoa-2021.rds", "londonR-census-ts021.rds", "mine.rds")
  file.create(file.path(dir, c(keep, "londonR-lsoa-2021.rds", "londonR-imd-2025.rds")))
  cached("boundaries-ward-2026", function() 1)
  expect_setequal(list.files(dir), c(keep, "londonR-boundaries-ward-2026.rds"))

  dir.create(tile_dir())
  tiles <- file.path(tile_dir(), c("old.png", "new.png"))
  file.create(tiles)
  Sys.setFileTime(tiles[1], Sys.time() - 200 * 24 * 3600)
  remove_old_tiles()
  expect_equal(list.files(tile_dir()), "new.png")
})

test_that("rounding keeps neighbours together", {
  square <- function(x) {
    sf::st_polygon(list(cbind(c(x, x + 100.4, x + 100.4, x, x), c(0, 0, 100.3, 100.3, 0))))
  }
  x <- sf::st_sf(a = 1:2, geometry = sf::st_sfc(square(0.2), square(100.6), crs = 27700))
  y <- round_coordinates(x)
  xy <- sf::st_coordinates(y)[, 1:2]
  expect_equal(xy, round(xy))
  expect_equal(sf::st_crs(y), sf::st_crs(x))
  expect_equal(sum(sf::st_area(y)), sf::st_area(sf::st_union(y)))
})
