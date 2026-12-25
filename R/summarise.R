#' Summarise a value for each area
#'
#' @param data A data frame with an area code column, see [add_geography()].
#' @param by Area code column, such as `lad26cd`.
#' @param value Column to summarise. Missing values are left out.
#' @param stat `"percent"`, `"median"` or `"mean"`.
#' @param event For `"percent"`: the value to count. Not needed if `value` is
#'   `TRUE`/`FALSE`.
#' @param min_n Areas with fewer non-missing values are suppressed: `n` and
#'   `value` are `NA`.
#' @return A data frame with the code column, `n`, `value` and `suppressed`.
#' @export
#' @examples
#' example_patients |>
#'   add_geography(postcode, to = "borough") |>
#'   summarise_area(lad26cd, pcr, min_n = 50)
summarise_area <- function(data, by, value, stat = c("percent", "median", "mean"),
                           event = NULL, min_n = 50) {
  check_data_frame(data)
  stat <- rlang::arg_match(stat)
  by_name <- rlang::as_name(rlang::ensym(by))
  if (!by_name %in% names(data)) {
    cli::cli_abort("{.arg data} has no column {.field {by_name}}.")
  }
  x <- rlang::eval_tidy(rlang::enquo(value), data)
  if (length(x) != nrow(data)) {
    cli::cli_abort("{.arg value} must be a column of {.arg data}.")
  }
  if (stat == "percent") {
    if (!is.null(event)) x <- x == event
    if (!is.logical(x)) {
      cli::cli_abort("Say which value to count with {.arg event}, such as {.code event = 1}.")
    }
  }
  fun <- switch(stat,
    percent = function(v) 100 * mean(v), median = stats::median, mean = mean
  )
  groups <- split(x[!is.na(x)], as.character(data[[by_name]])[!is.na(x)])
  n <- lengths(groups, use.names = FALSE)
  small <- n < min_n
  out <- data.frame(
    code = as.character(names(groups)),
    n = ifelse(small, NA_integer_, n),
    value = ifelse(small, NA_real_, vapply(groups, function(v) as.numeric(fun(v)), 0)),
    suppressed = small,
    row.names = NULL
  )
  names(out)[1] <- by_name
  out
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
    cli::cli_abort("{.arg data} must have one row per area. See {.fn summarise_area}.")
  }
  lost <- setdiff(codes[!is.na(codes)], area)
  if (length(lost)) {
    cli::cli_warn(c(
      "{length(lost)} of {length(codes)} areas in {.arg data} have no boundary and are not on the map.",
      "i" = "Are both from the same year? First: {.val {utils::head(lost, 3)}}."
    ))
  }
  row <- match(area, codes)
  geom <- attr(boundaries, "sf_column")
  for (col in setdiff(names(data), c(data_col, geom))) {
    boundaries[[col]] <- data[[col]][row]
  }
  sf::st_as_sf(boundaries, sf_column_name = geom)
}
