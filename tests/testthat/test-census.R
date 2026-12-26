test_that("LSOAs are added up to MSOAs and boroughs", {
  local_toy_census()
  for (area in c("lsoa", "msoa", "borough")) {
    x <- london_census("age", area)
    expect_equal(sum(x$n), 4994 * 180)
    expect_false(anyNA(x))
    expect_equal(unique(round(x$percent, 6)), round(100 / 18, 6))
  }
  expect_equal(length(unique(x$lad26cd)), 33)
  expect_equal(length(unique(london_census("age", "msoa")$msoa21cd)), 1002)
  expect_error(london_census("age", "ward"), "must be")
  expect_error(london_census("shoe size"), "must be one of")
  expect_equal(london_census("ts007a", "borough"), x)
})

test_that("LSOA names lead to the right MSOA and borough", {
  p <- london_postcodes
  first <- match(names(area_names$lsoa21cd), p$lsoa21cd)
  expect_equal(unname(census_codes(names(area_names$lsoa21cd), "msoa")), p$msoa21cd[first])
  # Few borough borders moved after 2021, so a few postcodes differ.
  same <- census_codes(names(area_names$lsoa21cd), "borough") == p$lad26cd[first]
  expect_gt(mean(same), 0.99)
})

test_that("groups and subgroups are told apart", {
  x <- data.frame(
    id = c(1001, 1, 1002, 2, 3, 4, 101, 5, 6, 7),
    n = c(10, 1, 9, 4, 5, 3, 5, 2, 3, 6)
  )
  expect_equal(category_levels(x), list(fine = c(1, 2, 3, 4, 5, 6, 7), broad = c(1001, 4, 101, 7)))
})

test_that("rates use the residents of the chosen ages", {
  local_toy_census()
  code <- "E09000033"
  lsoas <- sum(sub(" [0-9]{3}[A-Z]$", "", area_names$lsoa21cd) == "Westminster")
  d <- data.frame(lad26cd = rep(code, 20), y = rep(c(TRUE, FALSE), c(5, 15)))
  s <- summarise_london(d, y, stat = "rate", min_n = 1)
  expect_equal(s$residents, 180 * lsoas)
  expect_equal(s$value, 1000 * 5 / (180 * lsoas))
  s <- summarise_london(d, TRUE, stat = "rate", ages = c(65, Inf), per = 100, min_n = 1)
  expect_equal(s$residents, 50 * lsoas)
  expect_equal(s$value, 100 * 20 / (50 * lsoas))
  expect_equal(summarise_london(d, y, stat = "rate", ages = c(0, 4), min_n = 1)$residents, 10 * lsoas)

  expect_error(summarise_london(d, y, stat = "rate", ages = c(63, 70)), "five-year bands")
  names(d)[1] <- "wd26cd"
  expect_error(summarise_london(d, y, by = "ward", stat = "rate"), "Rates need")
  p <- ggplot2::ggplot(example_patients, ggplot2::aes(postcode = postcode, value = TRUE)) +
    geom_london(stat = "rate", min_n = 1)
  drawn <- ggplot2::layer_data(p)
  s <- summarise_london(example_patients, TRUE, stat = "rate", min_n = 1)
  expect_equal(drawn$value[match(s$lad26cd, drawn$lad26cd)], s$value)
})

test_that("the included places are in London", {
  for (x in list(london_stations, london_hospitals, london_gps)) {
    expect_s3_class(x, "sf")
    expect_false(anyDuplicated(x$code) > 0)
    expect_true(all(x$lad26cd %in% names(area_names$lad26cd)))
    box <- sf::st_bbox(x)
    expect_true(box["xmin"] > -0.52 && box["xmax"] < 0.34 && box["ymin"] > 51.28 && box["ymax"] < 51.7)
  }
  expect_equal(london_stations$modes[london_stations$name == "Oxford Circus"], "tube")
  expect_true(any(grepl("St Thomas", london_hospitals$name)))
})

test_that("every listed topic comes with code that asks for it", {
  topics <- london_census_topics()
  for (i in seq_len(nrow(topics))) {
    call <- str2lang(topics$get_with[i])
    expect_identical(call[[1]], quote(london_census))
    expect_equal(census_table(call[[2]])$table, topics$table[i])
  }
})
