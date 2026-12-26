#' OpenStreetMap background
#'
#' Add it before other layers, because ggplot2 draws layers in order.
#' `geom_london(basemap = "osm")` is a shortcut for this.
#'
#' The copyright statement is added as the caption unless the plot has one. If
#' you set your own caption, include `london_credit("osm")`.
#'
#' Tiles are downloaded once and kept in [london_cache_dir()]. Needs the maptiles
#' and tidyterra packages.
#'
#' @param zoom Tile zoom level. Higher is more detailed; `NULL` chooses one.
#' @return A list of ggplot2 components.
#' @export
#' @examplesIf interactive()
#' library(ggplot2)
#' ggplot(example_patients, aes(postcode = postcode, value = pcr)) +
#'   basemap_london() +
#'   geom_london(area = "borough", alpha = 0.5) +
#'   scale_fill_viridis_c(option = "magma", begin = 0.2)
#'
#' # Points on a map
#' homes <- add_geography(example_patients, postcode, to = "borough", coords = TRUE)
#' homes <- sf::st_as_sf(homes, coords = c("long", "lat"), crs = 4326)
#' ggplot() + basemap_london() + geom_sf(data = homes, size = 0.2)
basemap_london <- function(zoom = NULL) {
  london <- sf::st_transform(london_boundaries("borough"), 3857)
  list(
    osm_layer(london, zoom),
    structure(list(crs = 3857, osm = TRUE), class = "london_map_setup")
  )
}

osm_layer <- function(x, zoom = NULL) {
  rlang::check_installed(c("maptiles", "tidyterra"), "to draw a basemap.")
  layers <- tidyterra::geom_spatraster_rgb(data = osm_tiles(x, zoom), maxcell = Inf)
  # tidyterra adds a coordinate system, which would replace the user's.
  Filter(function(l) !inherits(l, "Coord"), layers)
}

osm_tiles <- function(x, zoom = NULL) {
  dir.create(tile_dir(), recursive = TRUE, showWarnings = FALSE)
  remove_old_tiles()
  args <- list(
    x = x, provider = "OpenStreetMap", crop = TRUE, project = FALSE,
    cachedir = tile_dir()
  )
  if (!is.null(zoom)) args$zoom <- zoom
  do.call(maptiles::get_tiles, args)
}

# Sets the map projection and caption when added to a plot. Doing this on adding,
# not before, means a basemap keeps its projection when geom_london() follows, and
# settings the user made are left alone.
#' @exportS3Method ggplot2::ggplot_add
ggplot_add.london_map_setup <- function(object, plot, ...) {
  current <- plot$coordinates
  has_crs <- inherits(current, "CoordSf") && !is.null(current$crs)
  ours <- isTRUE(current$london)
  if (!has_crs && (isTRUE(current$default) || is.null(current)) ||
      ours && object$osm) {
    coord <- ggplot2::coord_sf(crs = object$crs, default = TRUE, expand = !object$osm)
    coord$london <- TRUE
    plot <- plot + coord
  }
  caption <- plot$labels$caption
  if (object$osm && (is.null(caption) || identical(caption, london_credit()))) {
    plot <- plot + ggplot2::labs(caption = london_credit("osm"))
  }
  plot
}
