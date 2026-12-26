#' Distance to the nearest hospital, station or other place
#'
#' Finds the nearest place for every postcode, on your own computer. Distances are
#' straight lines from the centre of the postcode, not walking or travel routes.
#'
#' Only places in `to` are considered. The datasets in this package end at the
#' London border, so near the border a place outside London may be closer.
#'
#' For minutes by public transport, use [add_travel_time()].
#'
#' @param data A data frame with full postcodes.
#' @param to Places as an sf object with points and a `name` column, such as
#'   [london_hospitals], [london_gps], [london_stations] or [london_bus_stops].
#'   Filter it first to choose a type, such as acute hospitals.
#' @param prefix Name for the new columns.
#' @inheritParams summarise_london
#' @return `data` with two new columns: `<prefix>`, the name of the nearest place,
#'   and `<prefix>_m`, the distance in metres. `NA` for postcodes that are not in
#'   London, with a warning.
#' @export
#' @examples
#' acute <- subset(london_hospitals, type == "acute")
#' d <- add_nearest(head(example_patients), acute, prefix = "hospital")
#' add_nearest(d, london_stations, prefix = "station")
add_nearest <- function(data, to, prefix = "nearest", postcode = NULL) {
  check_data_frame(data)
  if (!inherits(to, "sf") || !"name" %in% names(to) || !nrow(to)) {
    cli::cli_abort(
      "{.arg to} must be an sf object with a {.field name} column, such as {.code london_hospitals}."
    )
  }
  columns <- new_columns(data, prefix, "_m")
  pc <- postcode_values(data, rlang::enquo(postcode))

  row <- match_postcodes(pc)
  found <- !is.na(row)
  data[[columns[1]]] <- rep(NA_character_, nrow(data))
  data[[columns[2]]] <- rep(NA_real_, nrow(data))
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
    data[[columns[1]]][found] <- as.character(to$name)[nearest][i]
    data[[columns[2]]][found] <- round(metres[i])
  }
  data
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
