# OpenStreetMap background

Add it before other layers, because ggplot2 draws layers in order.
`geom_london(basemap = "osm")` is a shortcut for this.

## Usage

``` r
basemap_london(zoom = NULL)
```

## Arguments

- zoom:

  Tile zoom level. Higher is more detailed; `NULL` chooses one.

## Value

A list of ggplot2 components.

## Details

The copyright statement is added as the caption unless the plot has one.
If you set your own caption, include `london_credit("osm")`.

Tiles are downloaded once and kept in
[`london_cache_dir()`](https://tjebo.github.io/londonR/reference/london_cache_dir.md).
Needs the maptiles and tidyterra packages.

## Examples

``` r
if (FALSE) { # interactive()
library(ggplot2)
ggplot(example_patients, aes(postcode = postcode, value = pcr)) +
  basemap_london() +
  geom_london(area = "borough", alpha = 0.5) +
  scale_fill_viridis_c(option = "magma", begin = 0.2)

# Points on a map
homes <- add_geography(example_patients, postcode, to = "borough", coords = TRUE)
homes <- sf::st_as_sf(homes, coords = c("long", "lat"), crs = 4326)
ggplot() + basemap_london() + geom_sf(data = homes, size = 0.2)
}
```
