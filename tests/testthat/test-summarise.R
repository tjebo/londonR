d <- data.frame(
  lad26cd = rep(c("A", "B", "C"), c(50, 49, 60)),
  y = rep(c(TRUE, FALSE), length.out = 159),
  x = c(1:50, 1:49, rep(NA, 5), 1:55)
)

test_that("areas with exactly min_n are kept and smaller ones suppressed", {
  out <- summarise_area(d, lad26cd, y)
  expect_equal(out$lad26cd, c("A", "B", "C"))
  expect_equal(out$suppressed, c(FALSE, TRUE, FALSE))
  expect_equal(out$value, c(50, NA, 50))
  expect_equal(out$n, c(50, NA, 60))
})

test_that("median and mean ignore missing values", {
  out <- summarise_area(d, lad26cd, x, stat = "median", min_n = 1)
  expect_equal(out$value, c(25.5, 25, 28))
  expect_equal(out$n, c(50, 49, 55))
  expect_equal(summarise_area(d, lad26cd, x, stat = "mean", min_n = 1)$value[1], 25.5)
})

test_that("percent needs an event unless logical", {
  d$z <- ifelse(d$y, "yes", "no")
  expect_error(summarise_area(d, lad26cd, z), "event")
  expect_equal(
    summarise_area(d, lad26cd, z, event = "yes"), summarise_area(d, lad26cd, y)
  )
})

test_that("a join keeps every area and matches by code", {
  out <- join_boundaries(data.frame(lad26cd = c("C", "A"), value = c(3, 1)), toy_areas())
  expect_s3_class(out, "sf")
  expect_equal(out$value, c(1, NA, 3))
})

test_that("mismatched years are caught", {
  expect_error(
    join_boundaries(data.frame(lsoa11cd = "A"), toy_areas(col = "lsoa21cd")),
    "matching year"
  )
  expect_warning(
    join_boundaries(data.frame(lad26cd = c("A", "Z"), v = 1:2), toy_areas()),
    "1 of 2 areas"
  )
  expect_error(
    join_boundaries(data.frame(lad26cd = c("A", "A")), toy_areas()), "one row per area"
  )
  out <- join_boundaries(
    data.frame(lad11cd = "B", v = 9), toy_areas(), by = c(lad11cd = "lad26cd")
  )
  expect_equal(out$v, c(NA, 9, NA))
})

test_that("maps build for numbers and categories, with attribution", {
  x <- toy_areas()
  x$v <- c(1, NA, 3)
  p <- plot_london(x, v, caption = "Mine")
  expect_no_error(ggplot2::ggplot_build(p))
  expect_match(p$labels$caption, "Mine\n.*Crown copyright")
  expect_no_error(ggplot2::ggplot_build(plot_london(x, name)))
})
