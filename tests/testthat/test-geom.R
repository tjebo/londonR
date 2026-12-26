library(ggplot2)

test_that("the map shows the same numbers as the table", {
  local_toy_boroughs()
  p <- ggplot(example_patients, aes(postcode = postcode, value = pcr)) +
    geom_london(min_n = 100)
  drawn <- suppressWarnings(layer_data(p))
  s <- suppressWarnings(summarise_london(example_patients, pcr, min_n = 100))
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
  expect_error(layer_data(p + geom_london(area = "oa", stat = "mean")), "no boundaries")
  expect_error(p + geom_london(area = "county"), "must be one of")
  expect_error(
    layer_data(ggplot(example_patients, aes(value = pcr)) + geom_london()), "needs the aesthetics"
  )
})

test_that("the area and year are recognised from the codes", {
  for (col in setdiff(names(area_names), "lad26cd")) {
    expect_equal(expect_no_warning(detect_column(names(area_names[[col]]))), col)
  }
  # This LSOA is the same in both years.
  expect_warning(col <- detect_column("E01004736"), "fit both")
  expect_equal(col, "lsoa21cd")
  expect_equal(expect_no_warning(detect_column("E01004736", year = 2011)), "lsoa11cd")
  expect_error(detect_column("E01004736", area = "ward"), "do not fit")
  expect_error(detect_column("X"), "do not fit any London map")
})

test_that("the basemap sets projection and caption, and respects the user's", {
  skip_if_not_installed("tidyterra")
  skip_if_not_installed("terra")
  local_toy_boroughs()
  local_mocked_bindings(osm_tiles = function(x, zoom = NULL) {
    box <- sf::st_bbox(x)
    terra::rast(
      nrows = 4, ncols = 4, nlyrs = 3, crs = "EPSG:3857",
      extent = terra::ext(box[c("xmin", "xmax", "ymin", "ymax")]), vals = 200
    )
  })
  p <- ggplot(example_patients, aes(postcode = postcode, value = pcr))
  geoms <- function(p) vapply(p$layers, function(l) class(l$geom)[1], "")

  short <- p + geom_london(basemap = "osm")
  long <- p + basemap_london() + geom_london(alpha = 0.6)
  expect_equal(geoms(short), geoms(long))
  for (m in list(short, long, p + geom_london() + basemap_london())) {
    expect_equal(m$coordinates$crs, 3857)
    expect_equal(m$labels$caption, london_credit("osm"))
  }
  alpha <- function(p) p$layers[[length(p$layers)]]$aes_params$alpha
  expect_equal(alpha(short), 0.6)
  expect_equal(alpha(p + geom_london(basemap = "osm", alpha = 1)), 1)
  expect_equal((p + geom_london())$coordinates$crs, 27700)
  mine <- expect_no_message(p + labs(caption = "Mine") + coord_sf(crs = 4326) + geom_london(basemap = "osm"))
  expect_equal(mine$labels$caption, "Mine")
  expect_equal(mine$coordinates$crs, 4326)
  withr::local_pdf(NULL)
  expect_no_warning(print(short))
})

test_that("areas are drawn in the projection of the plot", {
  local_toy_boroughs()
  p <- ggplot(example_patients, aes(postcode = postcode, value = pcr)) + geom_london()
  for (crs in c(27700, 3857, 4326)) {
    q <- p
    if (crs != 27700) q <- p + coord_sf(crs = crs, expand = FALSE)
    built <- suppressMessages(ggplot_build(q))
    expect_equal(sf::st_crs(built$data[[1]]$geometry), sf::st_crs(crs))
    want <- sf::st_bbox(sf::st_transform(london_boundaries("borough"), crs))
    if (crs != 27700) {
      expect_equal(built$layout$panel_params[[1]]$x_range, unname(want[c("xmin", "xmax")]))
      expect_equal(built$layout$panel_params[[1]]$y_range, unname(want[c("ymin", "ymax")]))
    }
  }
})

test_that("areas without a value are grey, or left out on request", {
  local_toy_boroughs()
  few <- data.frame(
    lad26cd = rep(c("E09000001", "E09000002"), c(10, 9)), y = rep(c(TRUE, FALSE), length.out = 19)
  )
  p <- ggplot(few, aes(area_code = lad26cd, value = y))
  drawn <- suppressWarnings(layer_data(p + geom_london(stat = "percent", min_n = 10)))
  expect_equal(nrow(drawn), 33)
  expect_equal(sum(drawn$fill == "grey50"), 32)
  drawn <- suppressWarnings(
    layer_data(p + geom_london(stat = "percent", min_n = 10, show_na = FALSE))
  )
  expect_equal(drawn$lad26cd, "E09000001")
  withr::local_pdf(NULL)
  expect_no_error(suppressWarnings(
    print(p + geom_london(stat = "percent", min_n = 99, show_na = FALSE))
  ))

  s <- suppressWarnings(summarise_london(few, y, min_n = 10))
  expect_equal(nrow(layer_data(ggplot2::autoplot(s))), 33)
  expect_equal(nrow(layer_data(ggplot2::autoplot(s, show_na = FALSE))), 1)
  expect_match(ggplot2::autoplot(s, show_na = FALSE)$labels$caption, "^Missing areas have fewer than 10")
})
