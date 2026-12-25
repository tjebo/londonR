#' Map London
#'
#' @param x An sf object, usually from [join_boundaries()].
#' @param fill Column to colour areas by.
#' @param basemap `"none"` or `"osm"` for OpenStreetMap, which needs the
#'   maptiles and tidyterra packages and downloads a few map tiles.
#' @param title Plot title.
#' @param caption Added above the copyright statement, which is required.
#' @param alpha Opacity of the areas. Defaults to 1, or 0.6 on a basemap.
#' @param zoom Tile zoom level. Higher is more detailed; `NULL` chooses one.
#' @param linewidth Border width.
#' @param palette Viridis palette name.
#' @return A ggplot object.
#' @export
#' @examplesIf interactive()
#' london_imd(2025) |>
#'   join_boundaries(london_boundaries("lsoa")) |>
#'   plot_london(imd_decile, basemap = "osm", linewidth = 0)
plot_london <- function(x, fill, basemap = c("none", "osm"), title = NULL,
                        caption = NULL, alpha = NULL, zoom = NULL,
                        linewidth = 0.2, palette = "magma") {
  basemap <- rlang::arg_match(basemap)
  if (!inherits(x, "sf")) {
    cli::cli_abort("{.arg x} must be an sf object. See {.fn join_boundaries}.")
  }
  fill <- rlang::enquo(fill)
  values <- rlang::eval_tidy(fill, x)
  credit <- paste(
    "Contains National Statistics and Ordnance Survey data",
    "\u00a9 Crown copyright and database right"
  )

  p <- ggplot2::ggplot(x)
  if (basemap == "osm") {
    rlang::check_installed(c("maptiles", "tidyterra"), "to draw a basemap.")
    x <- sf::st_transform(x, 3857)
    tiles <- osm_tiles(x, zoom)
    p <- ggplot2::ggplot(x) +
      tidyterra::geom_spatraster_rgb(data = tiles, maxcell = Inf)
    credit <- paste0(credit, "\nMap data \u00a9 OpenStreetMap contributors")
  }
  box <- sf::st_bbox(x)
  # See-through black looks like the grey of missing areas, so leave it out.
  begin <- if (basemap == "osm") 0.2 else 0
  scale <- if (is.numeric(values)) {
    ggplot2::scale_fill_viridis_c(option = palette, begin = begin, na.value = "grey80")
  } else {
    ggplot2::scale_fill_viridis_d(option = palette, begin = begin, na.value = "grey80")
  }
  p +
    ggplot2::geom_sf(
      ggplot2::aes(fill = !!fill), colour = "black", linewidth = linewidth,
      alpha = if (is.null(alpha)) if (basemap == "osm") 0.6 else 1 else alpha
    ) +
    scale +
    ggplot2::coord_sf(
      xlim = box[c("xmin", "xmax")], ylim = box[c("ymin", "ymax")],
      crs = sf::st_crs(x), datum = NA
    ) +
    ggplot2::labs(
      title = title, fill = NULL, caption = paste(c(caption, credit), collapse = "\n")
    ) +
    ggplot2::theme_void() +
    ggplot2::theme(plot.caption = ggplot2::element_text(size = 7))
}

osm_tiles <- function(x, zoom = NULL) {
  dir.create(tile_dir(), recursive = TRUE, showWarnings = FALSE)
  args <- list(
    x = x, provider = "OpenStreetMap", crop = TRUE, project = FALSE,
    cachedir = tile_dir()
  )
  if (!is.null(zoom)) args$zoom <- zoom
  do.call(maptiles::get_tiles, args)
}
