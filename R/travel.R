#' Travel time to a hospital or GP by public transport
#'
#' Adds the hospital or GP practice that is quickest to reach by public transport,
#' and the minutes it takes. To get the time to one hospital, give only that one.
#'
#' The times are estimates, calculated in advance and included in the package, see
#' [london_hospital_times]. Postcodes stay on your computer. Times start in the
#' middle of the LSOA of each postcode, a small area of about 1,500 people, so all
#' postcodes in an LSOA get the same time. That is within 5 minutes for most
#' postcodes.
#'
#' For other places or times of day, londonR has a script, see [london_hospital_times].
#'
#' @param to [london_hospitals], or some rows of it, or all of [london_gps].
#' @inheritParams add_nearest
#' @return `data` with two new columns: `<prefix>`, the name of the place that is
#'   quickest to reach, and `<prefix>_min`, the minutes to get there. `NA` for
#'   postcodes that are not in London, with a warning.
#' @seealso [add_nearest()] for distances, to any place.
#' @export
#' @examples
#' patients <- head(example_patients)
#'
#' # The acute hospital that is quickest to reach
#' acute <- subset(london_hospitals, type == "acute")
#' add_travel_time(patients, acute, prefix = "hospital")
#'
#' # One hospital
#' moorfields <- subset(london_hospitals, grepl("Moorfields.*City Road", name))
#' add_travel_time(patients, moorfields, prefix = "moorfields")
add_travel_time <- function(data, to, prefix = "quickest", postcode = NULL) {
  check_data_frame(data)
  if (!is.data.frame(to) || !all(c("code", "name") %in% names(to)) || !nrow(to)) {
    cli::cli_abort(
      "{.arg to} must be {.code london_hospitals}, some rows of it, or {.code london_gps}."
    )
  }
  if (all(to$code %in% londonR::london_hospitals$code)) {
    times <- londonR::london_hospital_times
    times <- times[times$code %in% to$code, ]
  } else if (setequal(to$code, londonR::london_gps$code)) {
    times <- londonR::london_gp_times
  } else {
    cli::cli_abort(c(
      "Travel times are only included for {.code london_hospitals} and for the quickest of all {.code london_gps}.",
      "i" = "For other places, use {.fn add_nearest} for the distance, or the script in {.help london_hospital_times}."
    ))
  }
  columns <- new_columns(data, prefix, "_min")
  pc <- postcode_values(data, rlang::enquo(postcode))
  lsoa <- londonR::london_postcodes$lsoa21cd[match_postcodes(pc)]

  times <- times[times$lsoa21cd %in% lsoa, ]
  times <- times[order(times$minutes), ]
  best <- match(lsoa, times$lsoa21cd)
  data[[columns[1]]] <- as.character(to$name)[match(times$code[best], to$code)]
  data[[columns[2]]] <- times$minutes[best]
  data
}
