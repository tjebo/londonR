# Areas and the lookup columns that hold them, newest year first.
geographies <- data.frame(
  area = c("borough", "ward", "ward", "lsoa", "lsoa", "msoa", "msoa", "oa"),
  year = c(2026, 2026, 2011, 2021, 2011, 2021, 2011, 2021),
  column = c("lad26cd", "wd26cd", "wd11cd", "lsoa21cd", "lsoa11cd",
             "msoa21cd", "msoa11cd", "oa21cd")
)
area_types <- unique(geographies$area)

check_area <- function(area, arg = rlang::caller_arg(area), multiple = FALSE,
                       call = rlang::caller_env()) {
  bad <- setdiff(area, area_types)
  if (!is.character(area) || !length(area) || length(bad) ||
      (!multiple && length(area) != 1)) {
    cli::cli_abort(c(
      "{.arg {arg}} must be {if (multiple) 'any' else 'one'} of {.or {.val {area_types}}}.",
      if (arg == "by") c("i" = "Or a column of {.arg data}."),
      if (any(grepl("^[a-z]+[0-9]{2}$", bad))) {
        c("i" = "Choose older areas with {.arg year}, such as {.code year = 2011}.")
      }
    ), call = call)
  }
  area
}

# The lookup column for an area, the newest unless a year is given. Borough codes
# have not changed since 2011, so boroughs ignore the year.
area_column <- function(area, year = NULL, call = rlang::caller_env()) {
  src <- geographies[geographies$area == area, ]
  if (area == "borough") year <- NULL
  pick_year(src, year, area, call = call)$column
}

# Borough codes did not change, so any lad??cd column fits the borough map.
# Official files often have the names in capitals.
standard_column <- function(column) {
  sub("^lad[0-9]{2}cd$", "lad26cd", tolower(column))
}

# Columns of data that already hold this area, newest first.
existing_columns <- function(data, area) {
  known <- geographies$column[geographies$area == area]
  position <- match(standard_column(names(data)), known)
  names(data)[order(position)][seq_len(sum(!is.na(position)))]
}
