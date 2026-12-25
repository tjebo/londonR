#' Summarise a value for each London area
#'
#' Finds the area of every postcode, on your own computer, and summarises a
#' column for each area. The result can be drawn with `plot()` or `autoplot()`,
#' see [autoplot.london_summary()]. To summarise inside a ggplot, use
#' [geom_london()].
#'
#' @param data A data frame, one row per case.
#' @param value Column to summarise. Missing values are left out. For a rate of
#'   all rows, such as patients per 1,000 residents, use `TRUE`.
#' @param by The area: `"borough"`, `"ward"`, `"lsoa"`, `"msoa"` or `"oa"`,
#'   explained under Areas. If `data` already has such a column, such as `wd11cd` for wards, it is used.
#'   Otherwise areas are looked up from the postcodes. You can also give a column
#'   of your own, such as `by = my_area`.
#' @param year Year of the areas, such as 2011. By default, the year of the column
#'   in `data`, or else the newest (wards 2026, others 2021). If `data` has
#'   several years, the newest is used with a warning.
#' @param stat `"percent"`, `"median"`, `"mean"` or `"rate"`: events per 1,000
#'   residents in the 2021 census, see Rates.
#' @param event For `"percent"` and `"rate"`: the value to count. Not needed if `value` is
#'   `TRUE`/`FALSE`.
#' @param min_n In areas with fewer non-missing values, `n` and `value` are set
#'   to `NA`, with a warning. Maps draw these areas in grey. A message states the default of 10 the first time
#'   it is used in a session.
#' @param per For `"rate"`: per how many residents.
#' @param ages For `"rate"`: count only residents of these ages, such as
#'   `c(65, Inf)`. Must match five-year bands (0-4, 5-9, ... 85 and over). Your
#'   data are not filtered, so include only cases of the same ages.
#' @param postcode Column holding full postcodes. Found automatically if exactly
#'   one column is called `postcode`, `post_code`, `Postcode`, `pcd` or similar.
#' @return A data frame of class `london_summary` with one row per area that has
#'   data: the area code, `name` (if known), `n`, `value` and `suppressed`. Rates
#'   also have `residents`.
#' @section Rates:
#' A rate is only meaningful if the data contain all cases in an area. Patients of
#' one hospital do not: areas further away look healthier only because their
#' patients go elsewhere. Rates are not adjusted for age, and need boroughs, or
#' LSOAs or MSOAs of 2021.
#' @section Small numbers:
#' The default `min_n` of 10 is a starting point, not a privacy guarantee. For data
#' about people, check the minimum group size your data provider, ethics approval
#' or organisation requires before you share a table or map, and raise `min_n` if
#' needed. Small groups can make people identifiable.
#'
#' Small groups also give unreliable results: with 10 cases, one event more or less
#' changes a rate by 10 percentage points, so differences between areas can easily
#' be chance.
#' @inheritSection london_areas Areas
#' @export
#' @examples
#' summarise_london(example_patients, pcr, by = "borough")
#' summarise_london(example_patients, age, by = "borough", stat = "median")
summarise_london <- function(data, value, by = "borough",
                             stat = c("percent", "median", "mean", "rate"),
                             event = NULL, min_n = 10, year = NULL,
                             per = 1000, ages = NULL, postcode = NULL) {
  check_data_frame(data)
  stat <- rlang::arg_match(stat)
  value <- rlang::enquo(value)
  if (rlang::quo_is_missing(value)) {
    cli::cli_abort("Say which column to summarise with {.arg value}.")
  }
  x <- pull_column(data, value, "value")
  by <- resolve_by(data, rlang::enquo(by), year)

  if (!by$lookup) {
    codes <- data[[by$column]]
  } else {
    postcode <- rlang::enquo(postcode)
    pc <- if (rlang::quo_is_null(postcode)) {
      data[[find_postcode(data)]]
    } else {
      pull_column(data, postcode, "postcode")
    }
    codes <- postcode_area(pc, by$column)
  }
  population <- if (stat == "rate") residents(by$column, ages)
  out <- summarise_codes(codes, x, stat, event, min_n, population, per)
  if (missing(min_n)) inform_min_n(min_n)
  warn_small(sum(out$suppressed), min_n)
  new_london_summary(out, by$column, min_n)
}

pull_column <- function(data, quo, arg, call = rlang::caller_env()) {
  x <- rlang::eval_tidy(quo, data)
  # A column name in quotes works too.
  if (rlang::is_string(x) && x %in% names(data)) x <- data[[x]]
  if (arg == "value" && isTRUE(x)) x <- rep(TRUE, nrow(data))
  if (length(x) != nrow(data)) {
    cli::cli_abort("{.arg {arg}} must be a column of {.arg data}.", call = call)
  }
  x
}

# Which column holds the areas, and whether it must be looked up from postcodes.
resolve_by <- function(data, by, year, call = rlang::caller_env()) {
  expr <- rlang::quo_get_expr(by)
  symbol <- if (rlang::is_symbol(expr)) rlang::as_string(expr) else ""
  if (symbol %in% names(data)) return(list(column = symbol, lookup = FALSE))
  area <- if (symbol %in% area_types) symbol else rlang::eval_tidy(by, data)
  if (rlang::is_string(area) && !area %in% area_types && area %in% names(data)) {
    return(list(column = area, lookup = FALSE))
  }
  check_area(area, "by", call = call)

  found <- existing_columns(data, area)
  if (!is.null(year)) {
    column <- area_column(area, year, call = call)
    found <- found[standard_column(found) == column]
  }
  if (!length(found)) {
    return(list(column = area_column(area, year, call = call), lookup = TRUE))
  }
  if (length(found) > 1) {
    cli::cli_warn(c(
      "{.arg data} has several {area} columns: {.field {found}}. Using {.field {found[1]}}.",
      "i" = "Choose one with {.arg by} or {.arg year}."
    ), call = call)
  }
  list(column = found[1], lookup = FALSE)
}

find_postcode <- function(data, call = rlang::caller_env()) {
  plain <- gsub("[^a-z]", "", tolower(names(data)))
  hit <- names(data)[plain %in% c("postcode", "postcodes", "pcd", "pcds")]
  if (length(hit) != 1) {
    cli::cli_abort(c(
      if (length(hit)) "Several columns could hold the postcodes: {.field {hit}}."
      else "No postcode column was found.",
      "i" = "Name it with {.code postcode = your_column}."
    ), call = call)
  }
  hit
}

postcode_area <- function(postcode, column) {
  londonR::london_postcodes[[column]][match_postcodes(postcode)]
}

# The one place where values are summarised, used by tables and geom_london().
summarise_codes <- function(codes, x, stat, event, min_n,
                            population = NULL, per = 1000,
                            call = rlang::caller_env()) {
  if (stat %in% c("percent", "rate")) {
    if (!is.null(event)) x <- x == event
    if (!is.logical(x)) {
      cli::cli_abort(c(
        "{.val {stat}} needs a {.code TRUE}/{.code FALSE} column or an {.arg event}.",
        "i" = "Set the value to count, such as {.code event = 1}, or use {.code stat = \"median\"}."
      ), call = call)
    }
  } else if (!is.numeric(x) && !is.logical(x)) {
    cli::cli_abort("{.val {stat}} needs a numeric column.", call = call)
  }
  fun <- switch(stat,
    percent = function(v) 100 * mean(v), median = stats::median, mean = mean,
    rate = function(v) per * sum(v)
  )
  keep <- !is.na(x)
  groups <- split(x[keep], as.character(codes)[keep])
  n <- lengths(groups, use.names = FALSE)
  small <- n < min_n
  value <- vapply(groups, function(v) as.numeric(fun(v)), 0)
  if (stat == "rate") {
    people <- as.vector(population[names(groups)])
    value <- value / people
  }
  out <- data.frame(
    code = as.character(names(groups)),
    n = ifelse(small, NA_integer_, n),
    value = ifelse(small, NA_real_, value),
    suppressed = small,
    row.names = NULL
  )
  if (stat == "rate") out$residents <- people
  out
}

inform_min_n <- function(min_n) {
  cli::cli_inform(
    c("i" = "Areas with fewer than {min_n} values are set to NA and drawn in grey. Change this with {.arg min_n}."),
    .frequency = "once", .frequency_id = "londonR_min_n"
  )
}

warn_small <- function(count, min_n, facets = FALSE) {
  if (count > 0) {
    cli::cli_warn(
      "Set {count} area{?s} with fewer than {min_n} values to NA{if (facets) ' (counted in each facet)'}."
    )
  }
}

new_london_summary <- function(x, column, min_n) {
  known <- area_names[[standard_column(column)]]
  out <- x["code"]
  if (!is.null(known)) out$name <- unname(known[x$code])
  out <- cbind(out, x[names(x) != "code"])
  names(out)[1] <- column
  structure(out, class = c("london_summary", "data.frame"), min_n = min_n)
}

#' Join data to boundaries
#'
#' Keeps every area on the map, and warns when codes in `data` have no
#' boundary, which usually means the two are from different years.
#'
#' @param data A data frame with one row per area.
#' @param boundaries From [london_boundaries()].
#' @param by Code column in both. Found automatically if they share one. Use
#'   `c(lad11cd = "lad26cd")` if the names differ (data on the left).
#' @return `boundaries` with the columns of `data` added.
#' @export
#' @examplesIf interactive()
#' join_boundaries(london_imd(2025), london_boundaries("lsoa"))
join_boundaries <- function(data, boundaries, by = NULL) {
  check_data_frame(data)
  if (!inherits(boundaries, "sf")) {
    cli::cli_abort("{.arg boundaries} must come from {.fn london_boundaries}.")
  }
  if (is.null(by)) {
    by <- grep("cd$", intersect(names(data), names(boundaries)), value = TRUE)
    if (length(by) != 1) {
      cli::cli_abort(c(
        "{.arg data} and {.arg boundaries} do not share one area code column.",
        "i" = "{.arg data} has {.field {grep('cd$', names(data), value = TRUE)}}, {.arg boundaries} has {.field {grep('cd$', names(boundaries), value = TRUE)}}.",
        "i" = "Use boundaries of the matching year, or set {.arg by}."
      ))
    }
  }
  data_col <- if (is.null(names(by))) unname(by) else names(by)
  codes <- data[[data_col]]
  area <- boundaries[[unname(by)]]
  if (is.null(codes) || is.null(area)) {
    cli::cli_abort("The columns in {.arg by} were not found.")
  }
  if (anyDuplicated(codes[!is.na(codes)])) {
    cli::cli_abort("{.arg data} must have one row per area. See {.fn summarise_london}.")
  }
  lost <- setdiff(codes[!is.na(codes)], area)
  if (length(lost)) {
    cli::cli_warn(c(
      "{length(lost)} of {length(codes)} areas in {.arg data} have no boundary and are not on the map.",
      "i" = "Are both from the same year? First: {.val {utils::head(lost, 3)}}."
    ))
  }
  # Summaries repeat the area names, but only for areas that have data.
  if (inherits(data, "london_summary")) data$name <- NULL
  row <- match(area, codes)
  geom <- attr(boundaries, "sf_column")
  for (col in setdiff(names(data), c(data_col, geom))) {
    boundaries[[col]] <- data[[col]][row]
  }
  sf::st_as_sf(boundaries, sf_column_name = geom)
}
