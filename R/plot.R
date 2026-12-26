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
#' @param show_na Draw areas without a value, in grey? `FALSE` leaves them out.
#' @return A ggplot object.
#' @export
#' @examplesIf interactive()
#' london_imd_2025 |>
#'   join_boundaries(london_boundaries("lsoa")) |>
#'   plot_london(imd_decile, basemap = "osm", linewidth = 0)
plot_london <- function(x, fill, basemap = c("none", "osm"), title = NULL,
                        caption = NULL, alpha = NULL, zoom = NULL,
                        linewidth = 0.2, palette = "magma",
                        show_na = TRUE) {
  basemap <- rlang::arg_match(basemap)
  if (!inherits(x, "sf")) {
    cli::cli_abort("{.arg x} must be an sf object. See {.fn join_boundaries}.")
  }
  fill <- rlang::enquo(fill)
  values <- rlang::eval_tidy(fill, x)

  p <- ggplot2::ggplot(x)
  if (basemap == "osm") {
    x <- sf::st_transform(x, 3857)
    p <- ggplot2::ggplot(x) + osm_layer(x, zoom)
  }
  box <- sf::st_bbox(x)
  drawn <- if (show_na) x else x[!is.na(values), ]
  # See-through black looks like the grey of missing areas, so leave it out.
  begin <- if (basemap == "osm") 0.2 else 0
  scale <- if (is.numeric(values)) {
    ggplot2::scale_fill_viridis_c(option = palette, begin = begin, na.value = "grey80")
  } else {
    ggplot2::scale_fill_viridis_d(option = palette, begin = begin, na.value = "grey80")
  }
  p +
    ggplot2::geom_sf(
      ggplot2::aes(fill = !!fill), data = drawn, colour = "black", linewidth = linewidth,
      alpha = if (is.null(alpha)) if (basemap == "osm") 0.6 else 1 else alpha
    ) +
    scale +
    ggplot2::coord_sf(
      xlim = box[c("xmin", "xmax")], ylim = box[c("ymin", "ymax")],
      crs = sf::st_crs(x), datum = NA
    ) +
    ggplot2::labs(
      title = title, fill = NULL, caption = paste(c(caption, london_credit(basemap)), collapse = "\n")
    ) +
    ggplot2::theme_void() +
    # Smaller text can vanish in low-resolution images.
    ggplot2::theme(plot.caption = ggplot2::element_text(size = 9))
}

#' Copyright statement for maps
#'
#' Required on every published map. [plot_london()] and `autoplot()` add it for
#' you, and so does [basemap_london()]. With [geom_london()] and no basemap, add it
#' yourself.
#'
#' @param basemap `"none"` or `"osm"`.
#' @return A string.
#' @export
#' @examples
#' london_credit()
london_credit <- function(basemap = c("none", "osm")) {
  basemap <- rlang::arg_match(basemap)
  credit <- paste(
    "Contains National Statistics and Ordnance Survey data",
    "\u00a9 Crown copyright and database right"
  )
  if (basemap == "osm") {
    credit <- paste0(credit, "\nMap data \u00a9 OpenStreetMap contributors")
  }
  credit
}

#' Map a summary
#'
#' `plot()` draws the map. `autoplot()` returns it as a ggplot you can add to, and
#' needs `library(ggplot2)`. Both use [plot_london()] with boundaries of the matching
#' area and year.
#'
#' @param object,x From [summarise_london()].
#' @param ... Passed to [plot_london()], such as `basemap = "osm"` or `title`.
#' @param caption Defaults to a note on the areas without a value.
#' @param show_na Draw areas without a value, in grey? `FALSE` leaves them out.
#' @return `autoplot()` returns a ggplot; `plot()` returns `x`, invisibly.
#' @exportS3Method ggplot2::autoplot
#' @examplesIf interactive()
#' s <- summarise_london(example_patients, pcr, by = "borough")
#' plot(s)
#'
#' library(ggplot2)
#' autoplot(s, basemap = "osm", title = "PCR rate (%)")
autoplot.london_summary <- function(object, ..., caption = NULL,
                                    show_na = TRUE) {
  code <- intersect(standard_column(names(object)), boundary_sources()$code)
  if (length(code) != 1 || !"value" %in% names(object)) {
    cli::cli_abort(c(
      "This summary has no area code column with known boundaries.",
      "i" = "Name the column after its area and year, such as {.field lad26cd} or {.field wd11cd}, or use {.fn join_boundaries}."
    ))
  }
  names(object) <- standard_column(names(object))
  min_n <- attr(object, "min_n")
  if (is.null(caption)) {
    caption <- paste(
      if (show_na) "Grey" else "Missing", "areas have",
      if (is.null(min_n)) "no data or too few cases" else paste("fewer than", min_n, "cases")
    )
  }
  plot_london(
    join_boundaries(object, boundaries_for(code), by = code),
    .data$value, caption = caption, show_na = show_na, ...
  )
}

#' @rdname autoplot.london_summary
#' @export
plot.london_summary <- function(x, ...) {
  print(ggplot2::autoplot(x, ...))
  invisible(x)
}

boundaries_for <- function(code) {
  src <- boundary_sources()
  src <- src[src$code == code, ]
  london_boundaries(src$geography, src$year)
}
