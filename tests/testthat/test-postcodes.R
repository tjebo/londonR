test_that("postcodes are tidied", {
  expect_equal(
    clean_postcode(c("sw1a1aa", " E1  6AN", "n1", NA, "", "EC1A-1BB")),
    c("SW1A 1AA", "E1 6AN", NA, NA, NA, "EC1A 1BB")
  )
})

test_that("the lookup is complete and consistent", {
  p <- london_postcodes
  expect_gt(nrow(p), 330000)
  expect_false(anyDuplicated(p$postcode) > 0)
  expect_equal(p$active, is.na(p$terminated))
  expect_true(any(p$active) && any(!p$active))
  expect_equal(length(unique(p$lad26cd)), 33)
  expect_true(all(startsWith(p$lad26cd, "E09")))
  expect_false(anyNA(p[c("lsoa21cd", "lsoa11cd", "wd26cd")]))
  expect_equal(sum(is.na(p$wd11cd)), 1) # outside London in 2011
  expect_equal(clean_postcode(p$postcode[1:5000]), p$postcode[1:5000])
})

test_that("areas are added in the original row order", {
  d <- data.frame(id = 1:2, pc = c("sw1a1aa", "E1 6AN"))
  out <- add_geography(d, pc, coords = TRUE)
  expect_equal(out$id, 1:2)
  expect_equal(out$lad26cd, c("E09000033", "E09000001"))
  expect_equal(out$wd26cd[1], "E05013806")
  expect_equal(out$lsoa21cd[1], "E01004736")
  expect_equal(out$lat[1], 51.50101, tolerance = 1e-4)
})

test_that("terminated postcodes are matched", {
  old <- london_postcodes$postcode[!london_postcodes$active][1]
  expect_no_warning(out <- add_geography(data.frame(pc = old), pc, "borough"))
  expect_false(is.na(out$lad26cd))
})

test_that("unmatched postcodes warn without being printed", {
  d <- data.frame(pc = c("SW1A 1AA", "M1 1AE", NA, ""))
  w <- expect_warning(out <- add_geography(d, pc, "borough"), "3 of 4 rows")
  expect_match(conditionMessage(w), "2 had no postcode")
  expect_match(conditionMessage(w), "1 had a postcode")
  expect_no_match(conditionMessage(w), "M1")
  expect_equal(is.na(out$lad26cd), c(FALSE, TRUE, TRUE, TRUE))
})

test_that("existing columns are not overwritten", {
  expect_error(
    add_geography(data.frame(pc = "E1 6AN", lad26cd = "x"), pc, "borough"),
    "already has"
  )
})

test_that("the year picks older areas", {
  d <- data.frame(pc = "SW1A 1AA")
  expect_named(add_geography(d, pc), c("pc", "lad26cd", "wd26cd", "lsoa21cd"))
  expect_named(add_geography(d, pc, year = 2011), c("pc", "lad26cd", "wd11cd", "lsoa11cd"))
  expect_named(
    add_geography(d, pc, year = c(lsoa = 2011)), c("pc", "lad26cd", "wd26cd", "lsoa11cd")
  )
  expect_error(add_geography(d, pc, "ward", year = 2021), "Available")
  expect_error(add_geography(d, pc, "lsoa11"), "year = 2011")
})
