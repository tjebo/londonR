test_that("the nearest place matches a full search", {
  acute <- subset(london_hospitals, type == "acute")
  d <- example_patients[1:200, ]
  out <- add_nearest(d, acute, prefix = "hospital")
  expect_named(out, c(names(d), "hospital", "hospital_m"))
  p <- london_postcodes[match(d$postcode, london_postcodes$postcode), ]
  p <- sf::st_transform(sf::st_as_sf(p, coords = c("long", "lat"), crs = 4326), 27700)
  all <- unclass(sf::st_distance(p, sf::st_transform(acute, 27700)))
  expect_equal(out$hospital_m, round(apply(all, 1, min)))
  expect_equal(out$hospital, acute$name[apply(all, 1, which.min)])
})

test_that("distances are plausible and bad postcodes give NA", {
  d <- data.frame(pcd = c("SW1A 1AA", "M1 1AE", "SW1A 1AA"))
  expect_warning(out <- add_nearest(d, london_stations), "1 of 3 rows")
  expect_equal(is.na(out$nearest_m), c(FALSE, TRUE, FALSE))
  expect_lt(out$nearest_m[1], 800) # Buckingham Palace
  expect_error(suppressWarnings(add_nearest(out, london_gps)), "already has")
  expect_error(add_nearest(d, data.frame(name = 1)), "sf object")
})

test_that("the included area datasets are complete", {
  lsoas <- names(area_names$lsoa21cd)
  expect_setequal(london_air_quality$lsoa21cd, lsoas)
  expect_false(anyNA(london_air_quality))
  expect_true(all(london_air_quality$pm25 < london_air_quality$pm10))
  expect_setequal(london_transport_access$lsoa11cd, names(area_names$lsoa11cd))
  expect_s3_class(london_transport_access$ptal, "ordered")
  # A better level always means a higher index.
  tops <- tapply(london_transport_access$ptai, london_transport_access$ptal, median)
  expect_true(all(diff(tops[!is.na(tops)]) > 0))

  expect_equal(nrow(london_crime), length(lsoas) * nlevels(london_crime$category))
  expect_false(anyDuplicated(london_crime[c("lsoa21cd", "category")]) > 0)
  expect_equal(sum(london_crime$residents) / nlevels(london_crime$category), 8799728, tolerance = 1e-4)
  expect_setequal(london_travel_times$lsoa11cd, names(area_names$lsoa11cd))
  times <- unlist(london_travel_times[-1])
  expect_true(all(times > 0 & times <= 120))
  # Public transport times include walking all the way.
  expect_true(all(london_travel_times$gp_public_transport <= london_travel_times$gp_walking + 1))
  expect_match(levels(london_crime$category), "^[a-z_]+$")
  expect_match(london_hospitals$type, "^[a-z_]+$")
  expect_equal(nrow(london_homicides), 33 * length(2003:2025))
  expect_gt(sum(london_homicides$n[london_homicides$name == "City of London"]), 0)

  expect_true(all(diff(london_weather$month) %in% 28:31))
  expect_true(all(london_weather$temp_max > london_weather$temp_min))
  expect_true(all(london_bus_stops$lad26cd %in% names(area_names$lad26cd)))
})

test_that("included points can be filtered without loading sf first", {
  skip_on_cran()
  skip_if_not(nzchar(system.file(package = "londonR", "R", "londonR.rdb")), "needs an installed londonR")
  code <- paste(
    "library(londonR); x <- subset(london_hospitals, type == 'acute');",
    "stopifnot(inherits(x, 'sf'), inherits(x$geometry, 'sfc'))"
  )
  status <- system2(file.path(R.home("bin"), "Rscript"), c("-e", shQuote(code)), stdout = FALSE, stderr = FALSE)
  expect_equal(status, 0)
})
