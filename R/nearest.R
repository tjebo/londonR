#' Nearest hospital, GP, station or other place, by distance or travel time
#'
#' Finds the nearest place for every postcode, on your own computer: in a straight
#' line, or the one that is quickest to reach by public transport.
#'
#' Only places in `to` are considered, so filter it first to choose a type, such as
#' acute hospitals, or a single hospital. The datasets in this package end at the
#' London border, so near the border a place outside London may be closer.
#'
#' @section Distance:
#' `by = "distance"` is the default and works for any place. Distances are straight lines from the centre
#' of the postcode, not walking or travel routes.
#'
#' @section Travel time by public transport:
#' `by = "time"` currently works only for [london_hospitals], or some rows of it, and
#' for all of [london_gps]. The times are estimates for a weekday morning, calculated in
#' advance and included in the package. They start at one central postcode of each LSOA,
#' a small area of about 1,500 people, so all postcodes in an LSOA get the same time.
#' That is within 5 minutes for most postcodes. See [london_hospital_times] for details
#' and limits.
#'
#' For **other places, days or times**, such as stations, single GP practices or your
#' own clinics, londonR comes with a script that calculates them on your computer. Copy
#' it to your project with
#'
#' `file.copy(system.file("scripts/travel_times.R", package = "londonR"), ".")`
#'
#' @param data A data frame with full postcodes.
#' @param to Places as an sf object with points and a `name` column, such as
#'   [london_hospitals], [london_gps], [london_stations] or [london_bus_stops].
#' @param by `"distance"`, the default, for a straight line, or `"time"` for public
#'   transport, which currently works only for hospitals and GPs.
#' @param prefix Name for the new columns.
#' @inheritParams summarise_london
#' @return `data` with two new columns: `<prefix>`, the name of the nearest place, and
#'   `<prefix>_m`, the distance in metres, or `<prefix>_min`, the travel time in minutes.
#'   `NA` for postcodes that are not in London, with a warning.
#' @export
#' @examples
#' patients <- head(example_patients)
#'
#' acute <- subset(london_hospitals, type == "acute")
#' d <- add_nearest(patients, acute, prefix = "hospital")
#' add_nearest(d, london_stations, prefix = "station")
#'
#' # The nearest place is not always the quickest to reach. For BR2 7BU, it is one
#' # Moorfields site by distance and another by public transport.
#' moorfields <- subset(london_hospitals, grepl("Moorfields", name))
#' add_nearest(patients, moorfields, prefix = "moorfields")
#' add_nearest(patients, moorfields, by = "time", prefix = "moorfields")
add_nearest <- function(data, to, by = c("distance", "time"), prefix = "nearest",
                        postcode = NULL) {
  by <- rlang::arg_match(by)
  check_data_frame(data)
  if (!inherits(to, "sf") || !"name" %in% names(to) || !nrow(to)) {
    cli::cli_abort(
      "{.arg to} must be an sf object with a {.field name} column, such as {.code london_hospitals}."
    )
  }
  times <- if (by == "time") included_times(to)
  columns <- new_columns(data, prefix, if (by == "time") "_min" else "_m")
  row <- match_postcodes(postcode_values(data, rlang::enquo(postcode)))
  found <- if (by == "time") quickest_place(row, to, times) else nearest_place(row, to)
  data[[columns[1]]] <- found$name
  data[[columns[2]]] <- found$value
  data
}

# Both take rows of london_postcodes, NA if not found, and return the name of the place
# and its distance in metres or travel time in minutes.
nearest_place <- function(row, to) {
  name <- rep(NA_character_, length(row))
  value <- rep(NA_real_, length(row))
  found <- !is.na(row)
  if (any(found)) {
    # Each postcode once, in British National Grid, where distances are in metres.
    unique_rows <- unique(row[found])
    from <- sf::st_as_sf(
      londonR::london_postcodes[unique_rows, c("long", "lat")],
      coords = c("long", "lat"), crs = 4326
    )
    from <- sf::st_transform(from, 27700)
    to <- sf::st_transform(to, 27700)
    nearest <- sf::st_nearest_feature(from, to)
    metres <- as.numeric(sf::st_distance(from, to[nearest, ], by_element = TRUE))
    i <- match(row[found], unique_rows)
    name[found] <- as.character(to$name)[nearest][i]
    value[found] <- round(metres[i])
  }
  list(name = name, value = value)
}

quickest_place <- function(row, to, times) {
  lsoa <- londonR::london_postcodes$lsoa21cd[row]
  times <- times[times$lsoa21cd %in% lsoa, ]
  times <- times[order(times$minutes), ]
  best <- match(lsoa, times$lsoa21cd)
  list(
    name = as.character(to$name)[match(times$code[best], to$code)],
    value = times$minutes[best]
  )
}

# The travel times to these places that come with the package.
included_times <- function(to, call = rlang::caller_env()) {
  if (!is.null(to$code)) {
    if (all(to$code %in% londonR::london_hospitals$code)) {
      times <- londonR::london_hospital_times
      return(times[times$code %in% to$code, ])
    }
    if (setequal(to$code, londonR::london_gps$code)) return(londonR::london_gp_times)
  }
  cli::cli_abort(c(
    "{.code by = \"time\"} currently works only for {.code london_hospitals} and for all of {.code london_gps}.",
    "i" = "For other places, use {.code by = \"distance\"}, or calculate the times with the script described in {.help add_nearest}."
  ), call = call)
}

# Names of the two columns to add, after checking that they are free.
new_columns <- function(data, prefix, suffix, call = rlang::caller_env()) {
  if (!rlang::is_string(prefix) || !nzchar(prefix)) {
    cli::cli_abort("{.arg prefix} must be one name.", call = call)
  }
  columns <- paste0(prefix, c("", suffix))
  clash <- intersect(columns, names(data))
  if (length(clash)) {
    cli::cli_abort(
      "{.arg data} already has column{?s} {.field {clash}}. Choose another {.arg prefix}.",
      call = call
    )
  }
  columns
}

postcode_values <- function(data, postcode) {
  if (rlang::quo_is_null(postcode)) {
    data[[find_postcode(data)]]
  } else {
    pull_column(data, postcode, "postcode")
  }
}
