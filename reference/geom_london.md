# Summarise and map London in one ggplot layer

Give it raw data with postcodes, and it finds the areas, summarises
`value` for each area and draws the map. Each facet is summarised on its
own. The numbers are the same as from
[`summarise_london()`](https://tjebo.github.io/londonR/reference/summarise_london.md).

## Usage

``` r
geom_london(
  mapping = NULL,
  data = NULL,
  area = NULL,
  stat = NULL,
  event = NULL,
  min_n = 10,
  year = NULL,
  per = 1000,
  ages = NULL,
  show_na = TRUE,
  basemap = c("none", "osm"),
  ...,
  show.legend = NA,
  inherit.aes = TRUE
)
```

## Arguments

- mapping, data:

  As in
  [`ggplot2::geom_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html).

- area:

  Area to draw: `"borough"`, `"ward"`, `"lsoa"` or `"msoa"`, explained
  under Areas. `"oa"` cannot be drawn. Defaults to `"borough"` for
  `postcode`. For `area_code`, the area is recognised from the codes.

- stat:

  `"percent"`, `"median"`, `"mean"`, `"rate"`, or `"identity"` to draw
  values as they are, with one row per area. Defaults to `"percent"` for
  postcodes and `"identity"` for area codes.

- event, min_n, per, ages:

  See
  [`summarise_london()`](https://tjebo.github.io/londonR/reference/summarise_london.md).
  Not used by `"identity"`.

- year:

  Year of the areas. Defaults to the newest for `postcode`, and is
  recognised from the codes for `area_code`. If they fit several years,
  the newest is used with a warning.

- show_na:

  Draw areas without a value, in grey? These have no data or fewer than
  `min_n` values. Set another colour with the scale, such as
  `scale_fill_viridis_c(na.value = "black")`. `FALSE` leaves them out.

- basemap:

  `"none"`, or `"osm"` for OpenStreetMap behind the areas. This covers
  layers added earlier; use
  [`basemap_london()`](https://tjebo.github.io/londonR/reference/basemap_london.md)
  first to avoid that. The areas get `alpha = 0.6` unless you set it.
  See-through black looks like the grey of missing areas, so use a scale
  without it, such as
  `scale_fill_viridis_c(option = "magma", begin = 0.2)`.

- ...:

  Fixed settings for
  [`ggplot2::geom_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html),
  such as `linewidth = 0`.

- show.legend, inherit.aes:

  As in
  [`ggplot2::geom_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html).

## Value

A list of ggplot2 components: the layer and a map coordinate system.

## Aesthetics

- `value` (required): the column to summarise.

- `postcode`: full postcodes, one row per case. Or

- `area_code`: a column of area codes, for data that already has them.

`fill` shows the summarised value. Use `fill = after_stat(n)` for the
number of cases.

## Attribution

Published maps need a copyright statement. It is added with
`basemap = "osm"`. Otherwise use `labs(caption = london_credit())`.

## Small numbers

The default `min_n` of 10 is a starting point, not a privacy guarantee.
For data about people, check the minimum group size your data provider,
ethics approval or organisation requires before you share a table or
map, and raise `min_n` if needed. Small groups can make people
identifiable.

Small groups also give unreliable results: with 10 cases, one event more
or less changes a rate by 10 percentage points, so differences between
areas can easily be chance.

## Areas

From largest to smallest, on average:

- `"borough"`: the 32 London boroughs and the City of London. Officially
  local authority districts (LAD).

- `"ward"`: electoral ward, the area that elects borough councillors.
  London has 704. Ward boundaries change more often than the others.

- `"msoa"`: Middle layer Super Output Area, a group of neighbouring
  LSOAs, usually with 5,000 to 15,000 residents. London has 1,002.

- `"lsoa"`: Lower layer Super Output Area, a group of neighbouring OAs,
  usually with 1,000 to 3,000 residents. London has 4,994. The Index of
  Multiple Deprivation (IMD) is published for LSOAs.

- `"oa"`: Output Area, the smallest census area, usually with 100 to 625
  residents. London has about 26,000. OAs can be added to data and
  summarised by, but not drawn, because londonR has no boundaries for
  them.

OAs, LSOAs and MSOAs were made for the census and are revised with each
one. LSOAs and MSOAs come in a 2011 and a 2021 version. Wards are
available for 2011 and 2026, and OAs for 2021 only. Counts are for the
newest version.

## Examples

``` r
if (FALSE) { # interactive()
library(ggplot2)
ggplot(example_patients, aes(postcode = postcode, value = pcr)) +
  geom_london(area = "borough") +
  scale_fill_viridis_c("PCR (%)", option = "magma") +
  labs(caption = london_credit()) +
  theme_void()

# Data that already has one row per area
ggplot(london_imd_2025, aes(area_code = lsoa21cd, value = imd_decile)) +
  geom_london(linewidth = 0)
}
```
