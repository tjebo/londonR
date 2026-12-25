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
  expect_error(london_imd(2020), "Available")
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
  for (y in imd_sources()$year) {
    d <- suppressMessages(london_imd(y))
    expect_false(anyNA(d))
    expect_setequal(d$imd_decile, 1:10)
    codes <- setdiff(london_postcodes[[names(d)[1]]], "E01024452")
    expect_equal(setdiff(codes, d[[1]]), character())
  }
})
