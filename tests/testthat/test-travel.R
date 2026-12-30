test_that("travel times are complete and plausible", {
  lsoas <- names(area_names$lsoa21cd)
  expect_setequal(london_gp_times$lsoa21cd, lsoas)
  expect_true(all(london_gp_times$code %in% london_gps$code))
  expect_setequal(london_hospital_times$code, london_hospitals$code)
  expect_setequal(london_hospital_times$lsoa21cd, lsoas)
  expect_equal(anyDuplicated(london_hospital_times[c("lsoa21cd", "code")]), 0)
  expect_true(all(london_hospital_times$minutes %in% 1:180))
  expect_gt(nrow(london_hospital_times), 0.99 * length(lsoas) * nrow(london_hospitals))

  # The Department for Transport found a similar time to general hospitals in 2019.
  acute <- london_hospitals$code[london_hospitals$type == "acute"]
  x <- london_hospital_times[london_hospital_times$code %in% acute, ]
  best <- tapply(x$minutes, x$lsoa21cd, min)
  expect_lt(abs(median(best) - median(london_travel_times$hospital_public_transport)), 5)
  both <- merge(
    data.frame(code = names(best), new = as.vector(best)), london_travel_times,
    by.x = "code", by.y = "lsoa11cd"
  )
  expect_gt(cor(both$new, both$hospital_public_transport), 0.7)
})

test_that("the quickest place is added to each postcode", {
  d <- example_patients[1:100, ]
  acute <- subset(london_hospitals, type == "acute")
  out <- add_nearest(d, acute, by = "time", prefix = "hospital")
  expect_named(out, c(names(d), "hospital", "hospital_min"))
  lsoa <- london_postcodes$lsoa21cd[match(d$postcode, london_postcodes$postcode)]
  for (i in 1:10) {
    x <- london_hospital_times[
      london_hospital_times$lsoa21cd == lsoa[i] & london_hospital_times$code %in% acute$code, ]
    expect_equal(out$hospital_min[i], min(x$minutes))
    expect_true(out$hospital[i] %in% acute$name[acute$code %in% x$code[x$minutes == min(x$minutes)]])
  }
  # One place is never quicker than the quickest of several.
  one <- add_nearest(d, acute[1, ], by = "time", prefix = "one")
  expect_equal(unique(one$one), acute$name[1])
  expect_true(all(one$one_min >= out$hospital_min))
  expect_false(anyNA(add_nearest(d, london_gps, by = "time")))
})

test_that("bad postcodes give NA and other places are refused", {
  d <- data.frame(pcd = c("SW1A 1AA", "M1 1AE", "SW1A 1AA"))
  expect_warning(out <- add_nearest(d, london_hospitals, by = "time"), "1 of 3 rows")
  expect_equal(is.na(out$nearest_min), c(FALSE, TRUE, FALSE))
  expect_error(add_nearest(d, london_gps[1:5, ], by = "time"), "currently works only")
  expect_error(add_nearest(d, london_stations, by = "time"), "currently works only")
  expect_error(suppressWarnings(add_nearest(out, london_hospitals, by = "time")), "already has")
  expect_error(add_nearest(d, london_hospitals, by = "train"), "must be one of")
})

test_that("distance and time can choose different places and be added together", {
  d <- data.frame(postcode = "BR2 7BU")
  moorfields <- subset(london_hospitals, grepl("Moorfields", name))
  out <- add_nearest(d, moorfields, prefix = "near")
  out <- add_nearest(out, moorfields, by = "time", prefix = "quick")
  expect_named(out, c("postcode", "near", "near_m", "quick", "quick_min"))
  expect_match(out$near, "St George")
  expect_match(out$quick, "City Road")
})
