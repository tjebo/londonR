library(ggplot2)

test_that("the map shows the same numbers as the table", {
  local_toy_boroughs()
  p <- ggplot(example_patients, aes(postcode = postcode, value = pcr)) +
    geom_london(min_n = 100)
  drawn <- expect_no_warning(layer_data(p))
  s <- summarise_london(example_patients, pcr, min_n = 100)
  expect_equal(nrow(drawn), 33)
  expect_equal(drawn$value[match(s$lad26cd, drawn$lad26cd)], s$value)
  expect_true(all(startsWith(drawn$fill, "#") | drawn$fill == "grey50"))
  withr::local_pdf(NULL)
  expect_no_error(print(p))
})

test_that("facets are summarised separately", {
  local_toy_boroughs()
  d <- example_patients
  d$sex <- rep(c("F", "M"), length.out = nrow(d))
  p <- ggplot(d, aes(postcode = postcode, value = age)) +
    geom_london(stat = "median", min_n = 10) + facet_wrap(~sex)
  drawn <- layer_data(p)
  expect_equal(nrow(drawn), 66)
  for (i in 1:2) {
    s <- summarise_london(d[d$sex == c("F", "M")[i], ], age, stat = "median", min_n = 10)
    one <- drawn[drawn$PANEL == i, ]
    expect_equal(one$value[match(s$lad26cd, one$lad26cd)], s$value)
  }
})

test_that("area codes are drawn as they are, or summarised on request", {
  local_toy_boroughs()
  s <- summarise_london(example_patients, pcr)
  p <- ggplot(s, aes(area_code = lad26cd, value = value)) + geom_london()
  drawn <- layer_data(p)
  expect_equal(drawn$value[match(s$lad26cd, drawn$lad26cd)], s$value)

  s$group <- ifelse(s$n > 150, "large", "small")
  expect_no_error(layer_data(
    ggplot(s, aes(area_code = lad26cd, value = group)) + geom_london()
  ))

  d <- add_geography(example_patients, postcode, to = "borough")
  p <- ggplot(d, aes(area_code = lad26cd, value = pcr))
  expect_error(layer_data(p + geom_london()), "one row per area")
  drawn <- layer_data(p + geom_london(stat = "percent"))
  expect_equal(drawn$value[match(s$lad26cd, drawn$lad26cd)], s$value)
})

test_that("mistakes stop with an error instead of an empty map", {
  local_toy_boroughs()
  p <- ggplot(example_patients, aes(postcode = postcode, value = age))
  expect_error(layer_data(p + geom_london()), "percent")
  expect_error(layer_data(p + geom_london(area = "oa21", stat = "mean")), "no boundaries")
  expect_error(p + geom_london(area = "county"), "must be one of")
  expect_error(
    layer_data(ggplot(example_patients, aes(value = pcr)) + geom_london()), "needs the aesthetics"
  )
})

test_that("the area is recognised from its codes", {
  expect_equal(detect_area(names(area_names$lsoa21cd)), "lsoa21")
  expect_equal(detect_area(names(area_names$lsoa11cd)), "lsoa11")
  expect_equal(detect_area(names(area_names$wd26cd)), "ward")
  expect_error(detect_area("E01000001"), "more than one map")
  expect_error(detect_area("X"), "not from London")
})
