#' Summarise and map London in one ggplot layer
#'
#' Give it raw data with postcodes, and it finds the areas, summarises `value`
#' for each area and draws the map. Each facet is summarised on its own. The
#' numbers are the same as from [summarise_london()].
#'
#' @section Aesthetics:
#' * `value` (required): the column to summarise.
#' * `postcode`: full postcodes, one row per case. Or
#' * `area_code`: area codes such as `lsoa21cd`, for data that already has them.
#'
#' `fill` shows the summarised value. Use `fill = after_stat(n)` for the number
#' of cases.
#'
#' @section Attribution: Published maps need a copyright statement. Add it with
#'   `labs(caption = london_credit())`.
#'
#' @param mapping,data As in [ggplot2::geom_sf()].
#' @param area Area to draw, see `by` in [summarise_london()]. Defaults to
#'   `"borough"` for postcodes, and is recognised from the codes for
#'   `area_code`.
#' @param stat `"percent"`, `"median"`, `"mean"`, or `"identity"` to draw values
#'   as they are, with one row per area. Defaults to `"percent"` for postcodes
#'   and `"identity"` for area codes.
#' @param event,min_n See [summarise_london()]. Not used by `"identity"`.
#' @param ... Fixed settings for [ggplot2::geom_sf()], such as `linewidth = 0`.
#' @param show.legend,inherit.aes As in [ggplot2::geom_sf()].
#' @return A list of ggplot2 components: the layer and a map coordinate system.
#' @export
#' @examplesIf interactive()
#' library(ggplot2)
#' ggplot(example_patients, aes(postcode = postcode, value = pcr)) +
#'   geom_london(area = "borough", min_n = 50) +
#'   scale_fill_viridis_c("PCR (%)", option = "magma") +
#'   labs(caption = london_credit()) +
#'   theme_void()
#'
#' # Data that already has one row per area
#' ggplot(london_imd(2025), aes(area_code = lsoa21cd, value = imd_decile)) +
#'   geom_london(linewidth = 0)
geom_london <- function(mapping = NULL, data = NULL, area = NULL, stat = NULL,
                        event = NULL, min_n = 50, ..., show.legend = NA,
                        inherit.aes = TRUE) {
  if (!is.null(area)) area <- rlang::arg_match0(area, names(geography_columns))
  if (!is.null(stat)) {
    stat <- rlang::arg_match0(stat, c("percent", "median", "mean", "identity"))
  }
  list(
    ggplot2::layer_sf(
      geom = ggplot2::GeomSf, stat = StatLondon, data = data, mapping = mapping,
      position = "identity", show.legend = show.legend, inherit.aes = inherit.aes,
      params = list(area = area, stat = stat, event = event, min_n = min_n, ...)
    ),
    ggplot2::coord_sf(crs = 27700, default = TRUE)
  )
}

#' ggproto object behind geom_london
#'
#' @format NULL
#' @usage NULL
#' @keywords internal
#' @export
StatLondon <- ggplot2::ggproto("StatLondon", ggplot2::StatSf,
  optional_aes = c("postcode", "area_code", "value"),
  default_aes = ggplot2::aes(fill = ggplot2::after_stat(value)),
  dropped_aes = c("postcode", "area_code", "value"),
  extra_params = c("na.rm", "area", "stat", "event", "min_n"),

  # Done for the whole layer, not in compute_panel(), because ggplot2 turns
  # errors there into a warning and an empty plot.
  compute_layer = function(self, data, params, layout) {
    if (nrow(data)) {
      data <- london_layer_data(
        data, params$area, params$stat, params$event, params$min_n
      )
    }
    ggplot2::ggproto_parent(ggplot2::StatSf, self)$compute_layer(
      data, params, layout
    )
  }
)

london_layer_data <- function(data, area, stat, event, min_n) {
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
    if (is.null(stat)) stat <- "percent"
    if (stat == "identity") {
      cli::cli_abort("{.code stat = \"identity\"} needs {.field area_code}, not {.field postcode}.", call = call)
    }
  } else {
    if (is.null(area)) area <- detect_area(data$area_code, call)
    if (is.null(stat)) stat <- "identity"
  }
  code <- geography_columns[[area]]
  if (!code %in% boundary_sources()$code) {
    cli::cli_abort("There are no boundaries for {.val {area}}.", call = call)
  }
  codes <- if (has[1]) postcode_area(data$postcode, area) else as.character(data$area_code)
  boundaries <- boundaries_for(code)

  panels <- lapply(split(seq_len(nrow(data)), data$PANEL, drop = TRUE), function(i) {
    d <- if (stat == "identity") {
      data.frame(code = codes[i], value = data$value[i])
    } else {
      summarise_codes(codes[i], data$value[i], stat, event, min_n, call = call)
    }
    names(d)[1] <- code
    out <- join_boundaries(d, boundaries, by = code)
    out$PANEL <- data$PANEL[i[1]]
    out$group <- seq_len(nrow(out))
    out
  })
  out <- do.call(rbind, unname(panels))
  geometry <- sf::st_geometry(out)
  out <- sf::st_drop_geometry(out)
  out$geometry <- geometry
  out
}

detect_area <- function(codes, call = rlang::caller_env()) {
  codes <- unique(as.character(codes[!is.na(codes)]))
  hits <- vapply(area_names, function(a) sum(codes %in% names(a)), 0L)
  best <- names(hits)[hits == max(hits) & hits > 0]
  areas <- setdiff(names(geography_columns), "ward26")
  areas <- areas[geography_columns[areas] %in% best]
  if (length(areas) != 1) {
    cli::cli_abort(c(
      if (length(areas)) "The area codes fit more than one map: {.val {areas}}."
      else "The area codes are not from London.",
      "i" = "Set {.arg area}, such as {.code area = \"lsoa21\"}."
    ), call = call)
  }
  areas
}
