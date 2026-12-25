# londonR

Get and map data about London in R.

- Assign postcodes to boroughs, wards and census areas **on your own computer**.
  All 333,116 London postcodes, active and terminated, come with the package.
- Download official boundaries and the Index of Multiple Deprivation (2015, 2019,
  2025) once, then reuse them.
- Map the result with ggplot2, optionally on OpenStreetMap.

```r
# install.packages("remotes")
remotes::install_github("tjebo/londonR")
```

## From postcodes to a map

```r
library(londonR)

example_patients |>                       # made-up data
  add_geography(postcode, to = "borough") |>
  summarise_area(lad26cd, pcr, min_n = 50) |>
  join_boundaries(london_boundaries("borough")) |>
  plot_london(value, basemap = "osm", title = "PCR rate (%)",
              caption = "Grey areas have less than 50 cases")
```

## Deprivation

```r
london_imd(2025) |>
  join_boundaries(london_boundaries("lsoa", year = 2021)) |>
  plot_london(imd_decile, linewidth = 0)
```

IMD 2025 uses 2021 LSOAs; 2019 and 2015 use 2011 LSOAs. Code columns carry the
year (`lsoa21cd`, `lsoa11cd`), and joining different years is an error.

`london_datasets()` lists everything available. Downloads are kept in
`london_cache_dir()`.

## Data licences

Data are under the Open Government Licence. Contains OS data © Crown copyright
and database right. Contains Royal Mail data © Royal Mail copyright and database
right. Contains National Statistics data © Crown copyright and database right.
Map data © OpenStreetMap contributors.

## For maintainers

The postcode lookup is rebuilt with `data-raw/london_postcodes.R`, which is in the
[GitHub repository](https://github.com/tjebo/londonR/tree/main/data-raw). Users
get new postcodes by updating londonR.
