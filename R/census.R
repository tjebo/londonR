nomis <- "https://www.nomisweb.co.uk/api/v01/dataset/"

# Census 2021 tables of counts, with short names for the most used ones.
# Nomis numbers datasets NM_<id>_1.
census_tables <- data.frame(
  topic = c("age", "sex", "ethnicity", "birth country", "religion", "english",
            "health", "disability", "unpaid care", "household type", "tenure",
            "housing type", "overcrowding", "cars", "work", "occupation",
            "travel to work", "qualifications", "household deprivation"),
  table = c("TS007A", "TS008", "TS021", "TS004", "TS030", "TS029",
            "TS037", "TS038", "TS039", "TS003", "TS054",
            "TS044", "TS052", "TS045", "TS066", "TS063",
            "TS061", "TS067", "TS011"),
  id = c(2020, 2028, 2041, 2024, 2049, 2048, 2055, 2056, 2057, 2023, 2072,
         2062, 2070, 2063, 2083, 2080, 2078, 2084, 2031),
  description = c(
    "Age in five-year bands", "Sex", "Ethnic group", "Country of birth", "Religion",
    "Proficiency in English", "General health", "Disability",
    "Provision of unpaid care", "Household composition", "Tenure",
    "Accommodation type", "Occupancy rating for bedrooms", "Car or van availability",
    "Economic activity", "Occupation", "Method used to travel to work",
    "Highest level of qualification", "Households by deprivation dimensions"
  )
)

#' Census 2021 for London
#'
#' Downloads a table for all London LSOAs on first use, then reads it from
#' [london_cache_dir()].
#'
#' Results for boroughs and MSOAs are sums of LSOAs. The Office for National
#' Statistics (ONS) slightly changes small counts to protect people, so sums can
#' differ a little from published totals.
#'
#' @param topic A topic from [london_census_topics()], such as `"ethnicity"`.
#' @param area `"lsoa"`, `"msoa"` or `"borough"`, see [london_areas]. The census
#'   uses 2021 areas.
#' @param detail Some tables have groups and subgroups, such as `"Asian, Asian
#'   British or Asian Welsh"` and `"...: Indian"`. `FALSE` returns the groups,
#'   `TRUE` the subgroups. Both add up to the total.
#' @inheritParams london_boundaries
#' @return A data frame with one row per area and category: the area code, `name`,
#'   `category`, `n`, `total` (all people or households in the area) and `percent`.
#' @source Office for National Statistics,
#'   [Census 2021](https://www.nomisweb.co.uk/sources/census_2021), from Nomis,
#'   [Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
#'   `london_datasets()` links to the page of each table.
#' @export
#' @examplesIf interactive()
#' # Choose a topic, then get its data
#' london_census_topics()
#' london_census("ethnicity", area = "borough")
#'
#' library(ggplot2)
#' health <- london_census("health", area = "msoa")
#' ggplot(health, aes(area_code = msoa21cd, value = percent)) +
#'   geom_london(linewidth = 0) +
#'   facet_wrap(~category)
london_census <- function(topic, area = "lsoa", detail = FALSE, refresh = FALSE) {
  src <- census_table(topic)
  if (!rlang::is_string(area) || !area %in% c("lsoa", "msoa", "borough")) {
    cli::cli_abort("{.arg area} must be {.or {.val {c('lsoa', 'msoa', 'borough')}}}.")
  }
  x <- cached(
    paste0("census-", tolower(src$table)), function() build_census(src), refresh
  )
  x <- x[if (detail) x$fine else x$broad, ]

  code <- census_codes(x$lsoa21cd, area)
  category <- factor(x$category, unique(x$category))
  sum_by <- function(v) stats::aggregate(v, list(category = category, code = code), sum)
  out <- sum_by(x$n)
  column <- area_column(area)
  out <- data.frame(
    code = out$code, name = unname(area_names[[column]][out$code]),
    category = out$category, n = out$x, total = sum_by(x$total)$x
  )
  names(out)[1] <- column
  out$percent <- 100 * out$n / out$total
  out
}

#' Census topics
#'
#' Lists the topics you can get with [london_census()]. To get the data, give it the
#' name in the column `topic`, such as `london_census("ethnicity")`. The data are
#' downloaded on first use.
#'
#' @return A data frame with the `topic`, the code that gets it (`get_with`), the
#'   census table and a description.
#' @export
#' @examples
#' london_census_topics()
#' @examplesIf interactive()
#' london_census("ethnicity", area = "borough")
london_census_topics <- function() {
  data.frame(
    topic = census_tables$topic, get_with = census_call(census_tables$topic),
    census_tables[c("table", "description")]
  )
}

census_call <- function(topic) sprintf("london_census(\"%s\")", topic)

census_table <- function(topic, call = rlang::caller_env()) {
  hit <- if (rlang::is_string(topic)) {
    which(census_tables$topic == tolower(topic) | census_tables$table == toupper(topic))
  }
  if (length(hit) != 1) {
    cli::cli_abort(
      "{.arg topic} must be one of {.or {.val {census_tables$topic}}}.", call = call
    )
  }
  census_tables[hit, ]
}

# LSOA names contain the names of the areas they belong to: "Barnet 018C" is in
# MSOA "Barnet 018" in the borough "Barnet".
census_codes <- function(lsoa, area) {
  if (area == "lsoa") return(lsoa)
  pattern <- if (area == "msoa") "[A-Z]$" else " [0-9]{3}[A-Z]$"
  parent <- sub(pattern, "", area_names$lsoa21cd[lsoa])
  names <- area_names[[area_column(area)]]
  names(names)[match(parent, names)]
}

build_census <- function(src) {
  url <- paste0(
    nomis, "NM_", src$id, "_1.data.csv?date=latest&geography=2013265927TYPE151",
    "&measures=20100"
  )
  read <- function(...) {
    file <- download(paste0(url, ...), ".csv")
    on.exit(unlink(file))
    utils::read.csv(file, encoding = "UTF-8")
  }
  first <- read("&recordlimit=1")
  # The table's own columns sit between those for the area and the measure.
  own <- names(first)[seq(match("GEOGRAPHY_SORTORDER", names(first)) + 1,
                          match("MEASURES", names(first)) - 1)]
  dimension <- grep("_NAME$", own, value = TRUE)
  if (length(dimension) != 1) cli::cli_abort("Table {src$table} has an unexpected layout.")
  # Nomis returns 25,000 rows at a time.
  pages <- lapply(seq(0, first$RECORD_COUNT - 1, by = 25000), function(o) {
    read("&select=geography_code,", tolower(sub("_NAME$", "", dimension)), ",",
         tolower(dimension), ",obs_value&recordoffset=",
         format(o, scientific = FALSE))
  })
  x <- do.call(rbind, pages)
  names(x) <- c("lsoa21cd", "id", "category", "n")
  if (nrow(x) != first$RECORD_COUNT || length(unique(x$lsoa21cd)) != 4994 ||
      anyNA(x$n)) {
    cli::cli_abort("The census download looks incomplete, so it was not saved. Try again.")
  }
  total <- x[x$id == 0, ]
  # Ids from 9990 are extra combinations of other categories.
  x <- x[x$id > 0 & x$id < 9990, ]
  x$total <- total$n[match(x$lsoa21cd, total$lsoa21cd)]
  levels <- category_levels(x)
  x$fine <- x$id %in% levels$fine
  x$broad <- x$id %in% levels$broad
  for (level in c("fine", "broad")) {
    if (abs(sum(x$n[x[[level]]]) / sum(total$n) - 1) > 0.001) {
      cli::cli_abort("The categories of table {src$table} do not add up, so it was not saved.")
    }
  }
  rownames(x) <- NULL
  x[c("lsoa21cd", "category", "n", "total", "fine", "broad")]
}

# Nomis gives groups an id above 100 and lists what belongs to them right after,
# sometimes with groups inside groups. A group ends once its finest categories add
# up to it. Nomis calculates groups from these, so the sums are exact.
category_levels <- function(x) {
  id <- unique(x$id)
  n <- vapply(id, function(i) sum(x$n[x$id == i]), 0)
  broad <- integer()
  k <- 1
  while (k <= length(id)) {
    broad <- c(broad, id[k])
    size <- if (id[k] > 100) n[k] else 0
    k <- k + 1
    while (size > 0 && k <= length(id)) {
      if (id[k] <= 100) size <- size - n[k]
      k <- k + 1
    }
  }
  list(fine = id[id <= 100], broad = broad)
}

# Residents per area, optionally in an age range, for rates.
residents <- function(column, ages = NULL, call = rlang::caller_env()) {
  area <- c(lsoa21cd = "lsoa", msoa21cd = "msoa", lad26cd = "borough")[standard_column(column)]
  if (is.na(area)) {
    cli::cli_abort(c(
      "Rates need boroughs, or LSOAs or MSOAs of 2021.",
      "i" = "The census has no residents for {.field {column}}."
    ), call = call)
  }
  x <- london_census("age", area = area)
  low <- as.numeric(sub("^Aged ([0-9]+).*", "\\1", x$category))
  low[grepl("under", x$category)] <- 0
  if (!is.null(ages)) {
    starts <- sort(unique(low))
    ends <- c(starts[-1] - 1, Inf)
    if (length(ages) != 2 || !ages[1] %in% starts || !ages[2] %in% ends) {
      cli::cli_abort(c(
        "{.arg ages} must match the five-year bands of the census.",
        "i" = "Such as {.code c(0, 19)}, {.code c(65, 74)} or {.code c(65, Inf)}. The last band starts at 85."
      ), call = call)
    }
    x <- x[low >= ages[1] & low <= ages[2], ]
  }
  tapply(x$n, x[[1]], sum)
}
