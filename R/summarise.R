#' Summarise a value for each London area
#'
#' Finds the area of every postcode, on your own computer, and summarises a
#' column for each area. The result can be drawn with `plot()` or `autoplot()`,
#' see [autoplot.london_summary()]. To summarise inside a ggplot, use
#' [geom_london()].
#'
#' @param data A data frame, one row per case.
#' @param value Column to summarise. Missing values are left out.
#' @param by The area: `"borough"`, `"ward"` (2026), `"ward11"`, `"lsoa21"`,
#'   `"lsoa11"`, `"msoa21"`, `"msoa11"` or `"oa21"`. Or a column of `data` that
#'   already holds the areas, such as `by = lad26cd`.
#' @param stat `"percent"`, `"median"` or `"mean"`.
#' @param event For `"percent"`: the value to count. Not needed if `value` is
#'   `TRUE`/`FALSE`.
#' @param min_n Areas with fewer non-missing values are suppressed: `n` and
#'   `value` are `NA`.
#' @param postcode Column holding full postcodes. Found automatically if exactly
#'   one column is called `postcode`, `post_code`, `Postcode`, `pcd` or similar.
#' @return A data frame of class `london_summary` with one row per area that has
#'   data: the area code, `name` (if known), `n`, `value` and `suppressed`.
#' @export
#' @examples
#' summarise_london(example_patients, pcr, by = "borough")
#' summarise_london(example_patients, age, by = "borough", stat = "median")
summarise_london <- function(data, value, by = "borough",
                             stat = c("percent", "median", "mean"),
                             event = NULL, min_n = 50, postcode = NULL) {
  check_data_frame(data)
  stat <- rlang::arg_match(stat)
  value <- rlang::enquo(value)
  if (rlang::quo_is_missing(value)) {
    cli::cli_abort("Say which column to summarise with {.arg value}.")
  }
  x <- pull_column(data, value, "value")
  by <- resolve_by(data, rlang::enquo(by))

  if (is.null(by$area)) {
    codes <- data[[by$column]]
  } else {
    postcode <- rlang::enquo(postcode)
    pc <- if (rlang::quo_is_null(postcode)) {
      data[[find_postcode(data)]]
    } else {
      pull_column(data, postcode, "postcode")
    }
    codes <- postcode_area(pc, by$area)
  }
  new_london_summary(
    summarise_codes(codes, x, stat, event, min_n), by$column, min_n
  )
}

pull_column <- function(data, quo, arg, call = rlang::caller_env()) {
  x <- rlang::eval_tidy(quo, data)
  # A column name in quotes works too.
  if (rlang::is_string(x) && x %in% names(data)) x <- data[[x]]
  if (length(x) != nrow(data)) {
    cli::cli_abort("{.arg {arg}} must be a column of {.arg data}.", call = call)
  }
  x
}

# Returns the code column of the result, and the area if it must be looked up.
resolve_by <- function(data, by, call = rlang::caller_env()) {
  expr <- rlang::quo_get_expr(by)
  if (rlang::is_symbol(expr) && rlang::as_string(expr) %in% names(data)) {
    return(list(column = rlang::as_string(expr), area = NULL))
  }
  x <- if (rlang::is_symbol(expr) && rlang::as_string(expr) %in% names(geography_columns)) {
    rlang::as_string(expr)
  } else {
    rlang::eval_tidy(by, data)
  }
  if (rlang::is_string(x)) {
    if (x %in% names(geography_columns)) {
      return(list(column = geography_columns[[x]], area = x))
    }
    if (x %in% names(data)) return(list(column = x, area = NULL))
  }
  cli::cli_abort(
    "{.arg by} must be a column of {.arg data} or one of {.val {names(geography_columns)}}.",
    call = call
  )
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

postcode_area <- function(postcode, area) {
  add_geography(
    data.frame(postcode = as.character(postcode)), postcode, to = area
  )[[geography_columns[[area]]]]
}

# The one place where values are summarised, used by tables and geom_london().
summarise_codes <- function(codes, x, stat, event = NULL, min_n = 50,
                            call = rlang::caller_env()) {
  if (stat == "percent") {
    if (!is.null(event)) x <- x == event
    if (!is.logical(x)) {
      cli::cli_abort(c(
        "{.val percent} needs a {.code TRUE}/{.code FALSE} column or an {.arg event}.",
        "i" = "Set the value to count, such as {.code event = 1}, or use {.code stat = \"median\"}."
      ), call = call)
    }
  } else if (!is.numeric(x) && !is.logical(x)) {
    cli::cli_abort("{.val {stat}} needs a numeric column.", call = call)
  }
  fun <- switch(stat,
    percent = function(v) 100 * mean(v), median = stats::median, mean = mean
  )
  keep <- !is.na(x)
  groups <- split(x[keep], as.character(codes)[keep])
  n <- lengths(groups, use.names = FALSE)
  small <- n < min_n
  value <- vapply(groups, function(v) as.numeric(fun(v)), 0)
  data.frame(
    code = as.character(names(groups)),
    n = ifelse(small, NA_integer_, n),
    value = ifelse(small, NA_real_, value),
    suppressed = small,
    row.names = NULL
  )
}

new_london_summary <- function(x, column, min_n) {
  known <- area_names[[boundary_code(column)]]
  out <- x["code"]
  if (!is.null(known)) out$name <- unname(known[x$code])
  out <- cbind(out, x[c("n", "value", "suppressed")])
  names(out)[1] <- column
  structure(out, class = c("london_summary", "data.frame"), min_n = min_n)
}

# Borough codes did not change, so any lad??cd column fits the borough map.
boundary_code <- function(column) sub("^lad[0-9]{2}cd$", "lad26cd", column)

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
