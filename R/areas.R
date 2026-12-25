#' London areas and their abbreviations
#'
#' The areas that londonR can add to postcodes, summarise by and draw.
#'
#' @section Areas:
#' From largest to smallest, on average:
#' * `"borough"`: the 32 London boroughs and the City of London. Officially local
#'   authority districts (LAD).
#' * `"ward"`: electoral ward, the area that elects borough councillors. London
#'   has 704. Ward boundaries change more often than the others.
#' * `"msoa"`: Middle layer Super Output Area, a group of neighbouring LSOAs,
#'   usually with 5,000 to 15,000 residents. London has 1,002.
#' * `"lsoa"`: Lower layer Super Output Area, a group of neighbouring OAs,
#'   usually with 1,000 to 3,000 residents. London has 4,994. The Index of
#'   Multiple Deprivation (IMD) is published for LSOAs.
#' * `"oa"`: Output Area, the smallest census area, usually with 100 to 625
#'   residents. London has about 26,000. OAs can be added to data and summarised
#'   by, but not drawn, because londonR has no boundaries for them.
#'
#' OAs, LSOAs and MSOAs were made for the census and are revised with each one.
#' LSOAs and MSOAs come in a 2011 and a 2021 version. Wards are available for 2011
#' and 2026, and OAs for 2021 only. Counts are for the newest version.
#'
#' @section Column names:
#' Code columns follow the Office for National Statistics: the area, the year and
#' `cd` for code. `lsoa21cd` is the code of a 2021 LSOA, `wd11cd` of a 2011 ward
#' and `lad26cd` of a borough (LAD) in 2026.
#'
#' @seealso [add_geography()], [summarise_london()], [geom_london()],
#'   [london_boundaries()]
#' @name london_areas
NULL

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
