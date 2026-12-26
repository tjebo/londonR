#' London boundaries
#'
#' Downloaded on first use, then read from [london_cache_dir()].
#'
#' @param geography `"borough"`, `"ward"`, `"lsoa"` or `"msoa"`, explained under
#'   Areas. There are no boundaries for `"oa"`.
#' @param year Year of the boundaries. Defaults to the newest: 2026 for boroughs
#'   and wards, 2021 for LSOAs and MSOAs. 2011 is available for all but
#'   boroughs, whose codes have not changed since.
#' @param refresh Download again?
#' @return An sf object in British National Grid (EPSG:27700) with a code
#'   column named as in [london_postcodes], and `name`. Coordinates are rounded to
#'   one metre.
#' @inheritSection london_areas Areas
#' @section Attribution: Maps must state "Contains National Statistics data
#'   (c) Crown copyright and database right" and "Contains Ordnance Survey data
#'   (c) Crown copyright and database right". [plot_london()] adds this.
#' @source
#'   * Boroughs and wards of 2026: [ONS Open Geography Portal](https://geoportal.statistics.gov.uk)
#'   * All others: [London Datastore boundary files](https://data.london.gov.uk/dataset/20od9)
#'
#'   Licence: [Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
#' @export
#' @examplesIf interactive()
#' london_boundaries("borough")
#' london_boundaries("ward", year = 2011)
london_boundaries <- function(geography = c("borough", "ward", "lsoa", "msoa"),
                              year = NULL, refresh = FALSE) {
  geography <- rlang::arg_match(geography)
  src <- boundary_sources()
  src <- pick_year(src[src$geography == geography, ], year, geography)
  cached(
    boundary_key(src), function() build_boundaries(src), refresh
  )
}

pick_year <- function(src, year, what, call = rlang::caller_env()) {
  if (is.null(year)) return(src[which.max(src$year), ])
  if (length(year) != 1 || !year %in% src$year) {
    cli::cli_abort(
      "No {what} data for {.val {year}}. Available: {.val {src$year}}.",
      call = call
    )
  }
  src[src$year == year, ]
}

build_boundaries <- function(src) {
  if (grepl("\\.zip$", src$url)) {
    zip <- download(src$url, ".zip")
    dir <- tempfile("londonR-shp-")
    on.exit(unlink(c(zip, dir), recursive = TRUE))
    utils::unzip(zip, exdir = dir)
    files <- list.files(dir, "\\.shp$", recursive = TRUE, full.names = TRUE)
    if (!is.na(src$file)) files <- files[basename(files) == src$file]
    if (!length(files)) cli::cli_abort("The download has no usable shapefile.")
  } else {
    files <- download(src$url, ".geojson")
    on.exit(unlink(files))
  }
  parts <- lapply(files, function(f) {
    x <- sf::st_read(f, quiet = TRUE)
    x <- sf::st_transform(x, 27700)
    out <- data.frame(x[[src$from_code]], x[[src$from_name]])
    names(out) <- c(src$code, "name")
    sf::st_sf(out, geometry = sf::st_geometry(x))
  })
  out <- round_coordinates(sf::st_make_valid(do.call(rbind, parts)))
  check_rows(out, src)
}

boundary_key <- function(src) paste0("boundaries-", src$geography, "-", src$year)

# Whole metres are more than enough for maps and make the saved files much
# smaller. Neighbours share their points, so no gaps appear between them.
round_coordinates <- function(x) {
  shape <- sf::st_set_precision(sf::st_geometry(x), 1)
  shape <- sf::st_as_sfc(sf::st_as_binary(shape), crs = sf::st_crs(x))
  sf::st_make_valid(sf::st_set_geometry(x, shape))
}

check_rows <- function(x, src) {
  if (!nrow(x) || anyDuplicated(x[[src$code]]) ||
      (!is.na(src$n) && nrow(x) != src$n)) {
    cli::cli_abort(c(
      "The downloaded data looks incomplete, so it was not saved.",
      "i" = "Got {nrow(x)} areas{if (!is.na(src$n)) paste0(', expected ', src$n)}."
    ))
  }
  x
}
