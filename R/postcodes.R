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

geography_columns <- c(
  borough = "lad26cd",
  ward = "wd26cd", ward26 = "wd26cd", ward11 = "wd11cd",
  msoa21 = "msoa21cd", lsoa21 = "lsoa21cd", oa21 = "oa21cd",
  msoa11 = "msoa11cd", lsoa11 = "lsoa11cd"
)

#' Add boroughs, wards or census areas to data containing postcodes
#'
#' Matching uses [london_postcodes] which is the postcode lookup included in this package.
#' No postcode leaves your computer.
#'
#' @param data A data frame.
#' @param postcode Column holding full postcodes, in any common format.
#' @param to Areas to add: any of `"borough"`, `"ward"` (2026), `"ward11"`,
#'   `"lsoa21"`, `"lsoa11"`, `"msoa21"`, `"msoa11"`, `"oa21"`.
#' @param coords Also add `lat` and `long`?
#' @return `data` with one code column per area, such as `lad26cd`. Postcodes
#'   that are not in London get `NA`, with a warning.
#' @export
#' @examples
#' add_geography(head(example_patients), postcode, to = c("borough", "lsoa21"))
add_geography <- function(data, postcode, to = c("borough", "ward", "lsoa21"),
                          coords = FALSE) {
  check_data_frame(data)
  to <- rlang::arg_match(to, names(geography_columns), multiple = TRUE)
  values <- rlang::eval_tidy(rlang::enquo(postcode), data)
  if (length(values) != nrow(data)) {
    cli::cli_abort("{.arg postcode} must be a column of {.arg data}.")
  }
  cols <- unique(c(geography_columns[to], if (coords) c("lat", "long")))
  clash <- intersect(cols, names(data))
  if (length(clash)) {
    cli::cli_abort("{.arg data} already has column{?s} {.field {clash}}.")
  }

  lookup <- londonR::london_postcodes
  row <- match(clean_postcode(values), lookup$postcode, incomparables = NA)
  for (col in cols) data[[col]] <- lookup[[col]][row]

  # Counts only: postcodes can identify people, so none is printed.
  missing <- sum(is.na(values) | !nzchar(trimws(as.character(values))))
  unmatched <- sum(is.na(row)) - missing
  if (missing || unmatched) {
    cli::cli_warn(c(
      "{missing + unmatched} of {nrow(data)} rows got no area.",
      if (missing) c("i" = "{missing} had no postcode."),
      if (unmatched) c("i" = "{unmatched} had a postcode that is not in London or not valid.")
    ))
  }
  data
}

check_data_frame <- function(x, arg = rlang::caller_arg(x),
                             call = rlang::caller_env()) {
  if (!is.data.frame(x)) {
    cli::cli_abort("{.arg {arg}} must be a data frame.", call = call)
  }
}
