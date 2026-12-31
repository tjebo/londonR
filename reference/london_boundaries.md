# London boundaries

Downloaded on first use, then read from
[`london_cache_dir()`](https://tjebo.github.io/londonR/reference/london_cache_dir.md).

## Usage

``` r
london_boundaries(
  geography = c("borough", "ward", "lsoa", "msoa"),
  year = NULL,
  refresh = FALSE
)
```

## Source

- Boroughs and wards of 2026: [ONS Open Geography
  Portal](https://geoportal.statistics.gov.uk)

- All others: [London Datastore boundary
  files](https://data.london.gov.uk/dataset/20od9)

Licence: [Open Government Licence
v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).

## Arguments

- geography:

  `"borough"`, `"ward"`, `"lsoa"` or `"msoa"`, explained under Areas.
  There are no boundaries for `"oa"`.

- year:

  Year of the boundaries. Defaults to the newest: 2026 for boroughs and
  wards, 2021 for LSOAs and MSOAs. 2011 is available for all but
  boroughs, whose codes have not changed since.

- refresh:

  Download again?

## Value

An sf object in British National Grid (EPSG:27700) with a code column
named as in
[london_postcodes](https://tjebo.github.io/londonR/reference/london_postcodes.md),
and `name`. Coordinates are rounded to one metre.

## Attribution

Maps must state "Contains National Statistics data (c) Crown copyright
and database right" and "Contains Ordnance Survey data (c) Crown
copyright and database right".
[`plot_london()`](https://tjebo.github.io/londonR/reference/plot_london.md)
adds this.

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
london_boundaries("borough")
london_boundaries("ward", year = 2011)
}
```
