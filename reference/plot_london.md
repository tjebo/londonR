# Map London

Map London

## Usage

``` r
plot_london(
  x,
  fill,
  basemap = c("none", "osm"),
  title = NULL,
  caption = NULL,
  alpha = NULL,
  zoom = NULL,
  linewidth = 0.2,
  palette = "magma",
  show_na = TRUE
)
```

## Arguments

- x:

  An sf object, usually from
  [`join_boundaries()`](https://tjebo.github.io/londonR/reference/join_boundaries.md).

- fill:

  Column to colour areas by.

- basemap:

  `"none"` or `"osm"` for OpenStreetMap, which needs the maptiles and
  tidyterra packages and downloads a few map tiles.

- title:

  Plot title.

- caption:

  Added above the copyright statement, which is required.

- alpha:

  Opacity of the areas. Defaults to 1, or 0.6 on a basemap.

- zoom:

  Tile zoom level. Higher is more detailed; `NULL` chooses one.

- linewidth:

  Border width.

- palette:

  Viridis palette name.

- show_na:

  Draw areas without a value, in grey? `FALSE` leaves them out.

## Value

A ggplot object.

## Examples

``` r
if (FALSE) { # interactive()
london_imd_2025 |>
  join_boundaries(london_boundaries("lsoa")) |>
  plot_london(imd_decile, basemap = "osm", linewidth = 0)
}
```
