# Copyright statement for maps

Required on every published map.
[`plot_london()`](https://tjebo.github.io/londonR/reference/plot_london.md)
and
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
add it for you, and so does
[`basemap_london()`](https://tjebo.github.io/londonR/reference/basemap_london.md).
With
[`geom_london()`](https://tjebo.github.io/londonR/reference/geom_london.md)
and no basemap, add it yourself.

## Usage

``` r
london_credit(basemap = c("none", "osm"))
```

## Arguments

- basemap:

  `"none"` or `"osm"`.

## Value

A string.

## Examples

``` r
london_credit()
#> [1] "Contains National Statistics and Ordnance Survey data © Crown copyright and database right"
```
