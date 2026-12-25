#' Tidy up postcodes
#'
#' Upper case, no stray characters, one space before the last three characters.
#'
#' @param x Character vector of postcodes.
#' @return Character vector. Values too short or long to be a full postcode
#'   become `NA`.
#' @export
#' @examples
#' clean_postcode(c("sw1a1aa", " E1  6AN", "N1"))
clean_postcode <- function(x) {
  x <- gsub("[^A-Z0-9]", "", toupper(as.character(x)))
  ok <- !is.na(x) & nchar(x) >= 5 & nchar(x) <= 7
  out <- rep(NA_character_, length(x))
  out[ok] <- sub("(.{3})$", " \\1", x[ok])
  out
}

#' Add boroughs, wards or census areas to data containing postcodes
#'
#' Matching uses [london_postcodes] which is the postcode lookup included in this package.
#' No postcode leaves your computer.
#'
#' @param data A data frame.
#' @param postcode Column holding full postcodes, in any common format.
#' @param to Areas to add: any of `"borough"`, `"ward"`, `"lsoa"`, `"msoa"` and
#'   `"oa"`, explained under Areas.
#' @param year Year of the areas. Defaults to the newest: 2026 for wards, 2021
#'   for LSOAs, MSOAs and OAs. Use 2011 for older wards, LSOAs and MSOAs, for
#'   example to join IMD 2019. To mix years, name them: `c(lsoa = 2011)` changes
#'   only the LSOAs. Borough codes are the same in every year.
#' @param coords Also add `lat` and `long`?
#' @return `data` with one code column per area, such as `lad26cd`. Postcodes
#'   that are not in London get `NA`, with a warning.
#' @inheritSection london_areas Areas
#' @inheritSection london_areas Column names
#' @export
#' @examples
#' add_geography(head(example_patients), postcode, to = c("borough", "lsoa"))
#' add_geography(head(example_patients), postcode, to = "lsoa", year = 2011)
add_geography <- function(data, postcode, to = c("borough", "ward", "lsoa"),
                          year = NULL, coords = FALSE) {
  check_data_frame(data)
  check_area(to, multiple = TRUE)
  if (!is.null(names(year))) check_area(names(year), "year", multiple = TRUE)
  columns <- vapply(to, function(area) {
    y <- if (is.null(names(year))) year else if (area %in% names(year)) year[[area]]
    area_column(area, y, call = rlang::caller_env(2))
  }, "")
  values <- rlang::eval_tidy(rlang::enquo(postcode), data)
  if (length(values) != nrow(data)) {
    cli::cli_abort("{.arg postcode} must be a column of {.arg data}.")
  }
  cols <- unique(c(columns, if (coords) c("lat", "long")))
  clash <- intersect(cols, names(data))
  if (length(clash)) {
    cli::cli_abort("{.arg data} already has column{?s} {.field {clash}}.")
  }

  lookup <- londonR::london_postcodes
  row <- match_postcodes(values)
  for (col in cols) data[[col]] <- lookup[[col]][row]
  data
}

# Rows of london_postcodes for these postcodes.
match_postcodes <- function(values) {
  row <- match(
    clean_postcode(values), londonR::london_postcodes$postcode, incomparables = NA
  )
  # Counts only: postcodes can identify people, so none is printed.
  missing <- sum(is.na(values) | !nzchar(trimws(as.character(values))))
  unmatched <- sum(is.na(row)) - missing
  if (missing || unmatched) {
    cli::cli_warn(c(
      "{missing + unmatched} of {length(values)} rows got no area.",
      if (missing) c("i" = "{missing} had no postcode."),
      if (unmatched) c("i" = "{unmatched} had a postcode that is not in London or not valid.")
    ))
  }
  row
}

check_data_frame <- function(x, arg = rlang::caller_arg(x),
                             call = rlang::caller_env()) {
  if (!is.data.frame(x)) {
    cli::cli_abort("{.arg {arg}} must be a data frame.", call = call)
  }
}
