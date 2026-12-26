d <- data.frame(
  lad26cd = rep(c("A", "B", "C"), c(50, 49, 60)),
  y = rep(c(TRUE, FALSE), length.out = 159),
  x = c(1:50, 1:49, rep(NA, 5), 1:55)
)

test_that("areas with exactly min_n are kept and smaller ones suppressed", {
  expect_warning(out <- summarise_london(d, y, by = lad26cd, min_n = 50), "Set 1 area ")
  expect_equal(out$lad26cd, c("A", "B", "C"))
  expect_equal(out$suppressed, c(FALSE, TRUE, FALSE))
  expect_equal(out$value, c(50, NA, 50))
  expect_equal(out$n, c(50, NA, 60))
})

test_that("median and mean ignore missing values", {
  out <- summarise_london(d, x, by = lad26cd, stat = "median", min_n = 1)
  expect_equal(out$value, c(25.5, 25, 28))
  expect_equal(out$n, c(50, 49, 55))
  expect_equal(summarise_london(d, x, by = lad26cd, stat = "mean", min_n = 1)$value[1], 25.5)
})

test_that("percent needs an event unless logical", {
  d$z <- ifelse(d$y, "yes", "no")
  expect_error(summarise_london(d, z, by = lad26cd), "event")
  expect_equal(
    summarise_london(d, z, by = lad26cd, event = "yes"), summarise_london(d, y, by = lad26cd)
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

test_that("areas are looked up from postcodes and match a separate calculation", {
  p <- example_patients
  out <- summarise_london(p, pcr, by = "borough", min_n = 1)
  code <- london_postcodes$lad26cd[match(p$postcode, london_postcodes$postcode)]
  expect_equal(out$value, as.vector(100 * tapply(p$pcr, code, mean)))
  expect_equal(out$n, as.vector(table(code)))
  expect_equal(out$name[out$lad26cd == "E09000033"], "Westminster")

  ward <- london_postcodes$wd11cd[match(p$postcode, london_postcodes$postcode)]
  age <- summarise_london(p, age, by = "ward", year = 2011, stat = "median", min_n = 1)
  expect_equal(age$value, as.vector(tapply(p$age, ward, median)))
})

test_that("by takes area names, columns and variables", {
  p <- add_geography(example_patients, postcode, to = "borough")
  want <- summarise_london(p, pcr, by = "borough")
  area <- "borough"
  expect_equal(summarise_london(p, pcr), want)
  expect_equal(summarise_london(p, "pcr", by = borough), want)
  expect_equal(summarise_london(p, pcr, by = area), want)
  expect_equal(summarise_london(p, pcr, by = lad26cd), want)
  expect_equal(summarise_london(p, pcr, by = "lad26cd"), want)
  expect_error(summarise_london(p, pcr, by = "county"), "Or a column of")
})

test_that("the postcode column is found only when unambiguous", {
  p <- example_patients
  want <- summarise_london(p, pcr)
  names(p)[names(p) == "postcode"] <- "Post_Code"
  expect_equal(summarise_london(p, pcr), want)
  p$pcd <- p$Post_Code
  expect_error(summarise_london(p, pcr), "Several columns")
  expect_equal(summarise_london(p, pcr, postcode = pcd), want)
  names(p)[names(p) %in% c("Post_Code", "pcd")] <- c("home", "work")
  expect_error(summarise_london(p, pcr), "No postcode column")
  expect_equal(summarise_london(p, pcr, postcode = "home"), want)
})

test_that("summaries plot themselves, also after filtering", {
  local_toy_boroughs()
  s <- summarise_london(example_patients, pcr)
  expect_s3_class(s, "london_summary")
  p <- ggplot2::autoplot(s, title = "Rate")
  expect_equal(p$labels$title, "Rate")
  expect_match(p$labels$caption, "fewer than 10 cases\n.*Crown copyright")
  drawn <- p$data
  expect_equal(nrow(drawn), 33)
  expect_false(anyNA(drawn$name))
  expect_equal(drawn$value[match(s$lad26cd, drawn$lad26cd)], s$value)

  few <- s[which(s$value > 3), ]
  expect_equal(sum(!is.na(ggplot2::autoplot(few)$data$value)), nrow(few))
  withr::local_pdf(NULL)
  expect_invisible(plot(s))

  names(s)[1] <- "lad11cd"
  expect_no_error(ggplot2::autoplot(s))
  names(s)[1] <- "my_area"
  expect_error(ggplot2::autoplot(s), "no area code column")
})

test_that("area columns in the data are used, with a warning if unclear", {
  p <- add_geography(example_patients, postcode, to = "ward", year = 2011)
  p$postcode <- NULL
  one <- expect_no_warning(summarise_london(p, pcr, by = "ward", min_n = 1))
  expect_named(one, c("wd11cd", "name", "n", "value", "suppressed"))

  p <- example_patients |>
    add_geography(postcode, to = "lsoa", year = 2011) |>
    add_geography(postcode, to = "lsoa")
  expect_warning(both <- summarise_london(p, pcr, by = "lsoa", min_n = 1), "several lsoa columns")
  expect_named(both[1], "lsoa21cd")
  old <- expect_no_warning(summarise_london(p, pcr, by = "lsoa", year = 2011, min_n = 1))
  expect_named(old[1], "lsoa11cd")
  # A year that is not in the data is looked up from the postcodes.
  p$lsoa11cd <- NULL
  expect_equal(summarise_london(p, pcr, by = "lsoa", year = 2011, min_n = 1), old)

  names(p)[names(p) == "lsoa21cd"] <- "LSOA21CD"
  s <- summarise_london(p, pcr, by = "lsoa", min_n = 1)
  expect_named(s[1], "LSOA21CD")
  expect_false(anyNA(s$name))
})

test_that("the default is announced once and small areas give a warning", {
  local_toy_boroughs()
  rlang::reset_message_verbosity("londonR_min_n")
  few <- data.frame(
    lad26cd = rep(c("E09000001", "E09000002", "E09000003"), c(10, 9, 1)), y = TRUE
  )
  expect_message(
    expect_warning(s <- summarise_london(few, y), "Set 2 areas with fewer than 10 values to NA"),
    "fewer than 10 values are set to NA"
  )
  expect_equal(s$suppressed, c(FALSE, TRUE, TRUE))
  expect_no_message(suppressWarnings(summarise_london(few, y)))
  expect_warning(summarise_london(few, y, min_n = 2), "Set 1 area with fewer than 2 values to NA")
  expect_no_warning(summarise_london(few, y, min_n = 1))

  # The map uses the same default, message and warning.
  rlang::reset_message_verbosity("londonR_min_n")
  p <- ggplot2::ggplot(few, ggplot2::aes(area_code = lad26cd, value = y))
  expect_message(
    expect_warning(ggplot2::layer_data(p + geom_london(stat = "percent")), "Set 2 areas"),
    "are set to NA"
  )
  few$g <- rep(1:2, 10)
  expect_warning(
    ggplot2::layer_data(
      ggplot2::ggplot(few, ggplot2::aes(area_code = lad26cd, value = y)) +
        geom_london(stat = "percent", min_n = 5) + ggplot2::facet_wrap(~g)
    ), "Set 2 areas .*in each facet"
  )

  # An explicit choice needs no message.
  rlang::reset_message_verbosity("londonR_min_n")
  expect_no_message(summarise_london(few, y, min_n = 1))
})
