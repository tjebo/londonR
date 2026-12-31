# London postcodes, active and terminated

Every postcode in the London region, with the areas it belongs to.
Column names carry the year of the geography (`lsoa11cd` is a 2011 LSOA,
`lsoa21cd` a 2021 one), and the boundaries from
[`london_boundaries()`](https://tjebo.github.io/londonR/reference/london_boundaries.md)
use the same names, so different years cannot be joined by accident.

## Usage

``` r
london_postcodes
```

## Format

A data frame with one row per postcode:

- postcode:

  Postcode, such as `"SW1A 1AA"`.

- active:

  `TRUE` if in use, `FALSE` if terminated.

- terminated:

  First day of the month of termination, `NA` if active.

- lad26cd:

  Borough code.

- wd26cd, wd11cd:

  Ward code, 2026 and 2011. 2011 wards are assigned through 2011 output
  areas; a few in the City of London span several wards and get the best
  fit. One Bromley postcode was outside London in 2011, so it has no
  `wd11cd`, and its other 2011 codes are not in London.

- msoa21cd, lsoa21cd, oa21cd:

  2021 census area codes.

- msoa11cd, lsoa11cd:

  2011 census area codes.

- lat, long:

  Location in degrees (WGS84).

[london_areas](https://tjebo.github.io/londonR/reference/london_areas.md)
explains the abbreviations.

`attr(london_postcodes, "retrieved")` gives the download date.

## Source

[Office for National Statistics (ONS) Postcode
Directory](https://geoportal.statistics.gov.uk/search?q=PRD_ONSPD).
Licence: [Open Government Licence
v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
Contains OS data (c) Crown copyright and database right. Contains Royal
Mail data (c) Royal Mail copyright and database right. Contains National
Statistics data (c) Crown copyright and database right.
