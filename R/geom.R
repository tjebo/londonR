#' Summarise and map London in one ggplot layer
#'
#' Give it raw data with postcodes, and it finds the areas, summarises `value`
#' for each area and draws the map. Each facet is summarised on its own. The
#' numbers are the same as from [summarise_london()].
#'
#' @section Aesthetics:
#' * `value` (required): the column to summarise.
#' * `postcode`: full postcodes, one row per case. Or
#' * `area_code`: a column of area codes, for data that already has them.
#'
#' `fill` shows the summarised value. Use `fill = after_stat(n)` for the number
#' of cases.
#'
#' @section Attribution: Published maps need a copyright statement. It is added
#'   with `basemap = "osm"`. Otherwise use `labs(caption = london_credit())`.
#'
#' @param mapping,data As in [ggplot2::geom_sf()].
#' @param area Area to draw: `"borough"`, `"ward"`, `"lsoa"` or `"msoa"`,
#'   explained under Areas. `"oa"` cannot be drawn. Defaults to `"borough"` for `postcode`. For `area_code`, the area is
#'   recognised from the codes.
#' @param year Year of the areas. Defaults to the newest for `postcode`, and is
#'   recognised from the codes for `area_code`. If they fit several years, the
#'   newest is used with a warning.
#' @param stat `"percent"`, `"median"`, `"mean"`, `"rate"`, or `"identity"` to draw values
#'   as they are, with one row per area. Defaults to `"percent"` for postcodes
#'   and `"identity"` for area codes.
#' @param event,min_n,per,ages See [summarise_london()]. Not used by `"identity"`.
#' @param show_na Draw areas without a value, in grey? These have no data or fewer
#'   than `min_n` values. Set another colour with the scale, such as
#'   `scale_fill_viridis_c(na.value = "black")`. `FALSE` leaves them out.
#' @param basemap `"none"`, or `"osm"` for OpenStreetMap behind the areas. This
#'   covers layers added earlier; use [basemap_london()] first to avoid that. The
#'   areas get `alpha = 0.6` unless you set it. See-through black looks like the
#'   grey of missing areas, so use a scale without it, such as
#'   `scale_fill_viridis_c(option = "magma", begin = 0.2)`.
#' @param ... Fixed settings for [ggplot2::geom_sf()], such as `linewidth = 0`.
#' @param show.legend,inherit.aes As in [ggplot2::geom_sf()].
#' @return A list of ggplot2 components: the layer and a map coordinate system.
#' @inheritSection summarise_london Small numbers
#' @inheritSection london_areas Areas
#' @export
#' @examplesIf interactive()
#' library(ggplot2)
#' ggplot(example_patients, aes(postcode = postcode, value = pcr)) +
#'   geom_london(area = "borough") +
#'   scale_fill_viridis_c("PCR (%)", option = "magma") +
#'   labs(caption = london_credit()) +
#'   theme_void()
#'
#' # Data that already has one row per area
#' ggplot(london_imd_2025, aes(area_code = lsoa21cd, value = imd_decile)) +
#'   geom_london(linewidth = 0)
geom_london <- function(mapping = NULL, data = NULL, area = NULL, stat = NULL,
                        event = NULL, min_n = 10, year = NULL,
                        per = 1000, ages = NULL, show_na = TRUE,
                        basemap = c("none", "osm"), ..., show.legend = NA,
                        inherit.aes = TRUE) {
  basemap <- rlang::arg_match(basemap)
  if (!is.null(area)) check_area(area)
  if (!is.null(stat)) {
    stat <- rlang::arg_match0(stat, c("percent", "median", "mean", "rate", "identity"))
  }
  params <- list(
    area = area, stat = stat, event = event, min_n = min_n, year = year,
    per = per, ages = ages,
    default_min_n = missing(min_n), show_na = show_na, ...
  )
  if (basemap == "osm" && is.null(params$alpha)) params$alpha <- 0.6
  list(
    if (basemap == "osm") basemap_london(),
    ggplot2::layer_sf(
      geom = ggplot2::GeomSf, stat = StatLondon, data = data, mapping = mapping,
      position = "identity", show.legend = show.legend, inherit.aes = inherit.aes,
      params = params
    ),
    structure(list(crs = 27700, osm = FALSE), class = "london_map_setup")
  )
}

#' ggproto object behind geom_london
#'
#' @return A ggproto object, used by [geom_london()].
#' @format NULL
#' @usage NULL
#' @keywords internal
#' @export
StatLondon <- ggplot2::ggproto("StatLondon", ggplot2::StatSf,
  optional_aes = c("postcode", "area_code", "value"),
  default_aes = ggplot2::aes(fill = ggplot2::after_stat(value)),
  dropped_aes = c("postcode", "area_code", "value"),
  extra_params = c("na.rm", "area", "stat", "event", "min_n", "year", "default_min_n",
                   "show_na", "per", "ages"),

  # Done for the whole layer, not in compute_panel(), because ggplot2 turns
  # errors there into a warning and an empty plot.
  compute_layer = function(self, data, params, layout) {
    if (nrow(data)) {
      data <- london_layer_data(
        data, params$area, params$stat, params$event, params$min_n, params$year,
        crs = layout$coord_params$crs, default_min_n = params$default_min_n,
        per = params$per, ages = params$ages
      )
      if (isFALSE(params$show_na)) data <- data[!is.na(data$value), ]
      if (!nrow(data)) return(data.frame())
    }
    ggplot2::ggproto_parent(ggplot2::StatSf, self)$compute_layer(
      data, params, layout
    )
  }
)

london_layer_data <- function(data, area, stat, event, min_n, year = NULL,
                              crs = NULL, default_min_n = FALSE,
                              per = 1000, ages = NULL) {
  call <- rlang::call2("geom_london")
  has <- c("postcode", "area_code") %in% names(data)
  if (sum(has) != 1 || !"value" %in% names(data)) {
    cli::cli_abort(
      "{.fn geom_london} needs the aesthetics {.field value} and either {.field postcode} or {.field area_code}.",
      call = call
    )
  }
  if (has[1]) {
    if (is.null(area)) area <- "borough"
    code <- area_column(area, year, call)
    if (is.null(stat)) stat <- "percent"
    if (stat == "identity") {
      cli::cli_abort("{.code stat = \"identity\"} needs {.field area_code}, not {.field postcode}.", call = call)
    }
  } else {
    code <- detect_column(data$area_code, area, year, call)
    if (is.null(stat)) stat <- "identity"
  }
  if (!code %in% boundary_sources()$code) {
    cli::cli_abort("There are no boundaries for {.val {area}}.", call = call)
  }
  codes <- if (has[1]) postcode_area(data$postcode, code) else as.character(data$area_code)
  boundaries <- boundaries_for(code)
  # ggplot2 converts layers to the plot's projection before this point, so the
  # areas added here must be converted too.
  if (!is.null(crs)) boundaries <- sf::st_transform(boundaries, crs)

  population <- if (stat == "rate") residents(code, ages, call)
  small <- 0
  panels <- lapply(split(seq_len(nrow(data)), data$PANEL, drop = TRUE), function(i) {
    d <- if (stat == "identity") {
      data.frame(code = codes[i], value = data$value[i])
    } else {
      summarise_codes(codes[i], data$value[i], stat, event, min_n, population, per,
                      call = call)
    }
    small <<- small + sum(d$suppressed)
    names(d)[1] <- code
    out <- join_boundaries(d, boundaries, by = code)
    out$PANEL <- data$PANEL[i[1]]
    out$group <- seq_len(nrow(out))
    out
  })
  if (stat != "identity") {
    if (isTRUE(default_min_n)) inform_min_n(min_n)
    warn_small(small, min_n, facets = length(panels) > 1)
  }
  out <- do.call(rbind, unname(panels))
  geometry <- sf::st_geometry(out)
  out <- sf::st_drop_geometry(out)
  out$geometry <- geometry
  out
}

# Finds the area and year whose codes fit best, among those the user allows.
detect_column <- function(codes, area = NULL, year = NULL,
                          call = rlang::caller_env()) {
  allowed <- geographies
  if (!is.null(area)) allowed <- allowed[allowed$area == area, ]
  if (!is.null(year)) {
    allowed <- allowed[allowed$area == "borough" | allowed$year == year, ]
  }
  codes <- unique(as.character(codes[!is.na(codes)]))
  hits <- vapply(allowed$column, function(col) sum(codes %in% names(area_names[[col]])), 0L)
  if (!any(hits > 0)) {
    cli::cli_abort(c(
      "The area codes do not fit any {if (is.null(area)) 'London' else area} map{if (!is.null(year)) paste(' of', year)}.",
      "i" = "Check {.field area_code}, {.arg area} and {.arg year}."
    ), call = call)
  }
  best <- allowed[hits == max(hits), ]
  if (nrow(best) > 1) {
    cli::cli_warn(c(
      "The {best$area[1]} codes fit both {best$year} boundaries. Using {best$year[1]}.",
      "i" = "Set {.arg year} to choose."
    ), call = call)
  }
  best$column[1]
}
