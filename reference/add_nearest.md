# Nearest hospital, GP, station or other place, by distance or travel time

Finds the nearest place for every postcode, on your own computer: in a
straight line, or the one that is quickest to reach by public transport.

## Usage

``` r
add_nearest(
  data,
  to,
  by = c("distance", "time"),
  prefix = "nearest",
  postcode = NULL
)
```

## Arguments

- data:

  A data frame with full postcodes.

- to:

  Places as an sf object with points and a `name` column, such as
  [london_hospitals](https://tjebo.github.io/londonR/reference/london_places.md),
  [london_gps](https://tjebo.github.io/londonR/reference/london_places.md),
  [london_stations](https://tjebo.github.io/londonR/reference/london_places.md)
  or
  [london_bus_stops](https://tjebo.github.io/londonR/reference/london_places.md).

- by:

  `"distance"`, the default, for a straight line, or `"time"` for public
  transport, which currently works only for hospitals and GPs.

- prefix:

  Name for the new columns.

- postcode:

  Column holding full postcodes. Found automatically if exactly one
  column is called `postcode`, `post_code`, `Postcode`, `pcd` or
  similar.

## Value

`data` with two new columns: `<prefix>`, the name of the nearest place,
and `<prefix>_m`, the distance in metres, or `<prefix>_min`, the travel
time in minutes. `NA` for postcodes that are not in London, with a
warning.

## Details

Only places in `to` are considered, so filter it first to choose a type,
such as acute hospitals, or a single hospital. The datasets in this
package end at the London border, so near the border a place outside
London may be closer.

## Distance

`by = "distance"` is the default and works for any place. Distances are
straight lines from the centre of the postcode, not walking or travel
routes.

## Travel time by public transport

`by = "time"` currently works only for
[london_hospitals](https://tjebo.github.io/londonR/reference/london_places.md),
or some rows of it, and for all of
[london_gps](https://tjebo.github.io/londonR/reference/london_places.md).
The times are estimates for a weekday morning, calculated in advance and
included in the package. They start at one central postcode of each
LSOA, a small area of about 1,500 people, so all postcodes in an LSOA
get the same time. That is within 5 minutes for most postcodes. See
[london_hospital_times](https://tjebo.github.io/londonR/reference/london_hospital_times.md)
for details and limits.

For **other places, days or times**, such as stations, single GP
practices or your own clinics, londonR comes with a script that
calculates them on your computer. Copy it to your project with

`file.copy(system.file("scripts/travel_times.R", package = "londonR"), ".")`

## Examples

``` r
patients <- head(example_patients)

acute <- subset(london_hospitals, type == "acute")
d <- add_nearest(patients, acute, prefix = "hospital")
add_nearest(d, london_stations, prefix = "station")
#>   id postcode age   pcr                           hospital hospital_m
#> 1  1 EC2M 7NX  59 FALSE                     Guy's Hospital       1595
#> 2  2   E1 8GW  66 FALSE                   The Royal London        994
#> 3  3  BR2 7BU  63 FALSE Princess Royal University Hospital       2754
#> 4  4  HA3 5EZ  77 FALSE       Northwick Park and St Mark's       3287
#> 5  5  NW6 5ED  74  TRUE                 St Mary's Hospital       2249
#> 6  6 SW17 7DA  76  TRUE               St George's Hospital       1328
#>            station station_m
#> 1 Liverpool Street        24
#> 2         Shadwell       514
#> 3     Hayes (Kent)       859
#> 4   Headstone Lane       805
#> 5     Kilburn Park       280
#> 6      Tooting Bec       423

# The nearest place is not always the quickest to reach. For BR2 7BU, it is one
# Moorfields site by distance and another by public transport.
moorfields <- subset(london_hospitals, grepl("Moorfields", name))
add_nearest(patients, moorfields, prefix = "moorfields")
#>   id postcode age   pcr                                    moorfields
#> 1  1 EC2M 7NX  59 FALSE    Moorfields Eye Hospital (City Road Campus)
#> 2  2   E1 8GW  66 FALSE    Moorfields Eye Hospital (City Road Campus)
#> 3  3  BR2 7BU  63 FALSE Moorfields Eye Centre at St George's Hospital
#> 4  4  HA3 5EZ  77 FALSE    Moorfields Eye Hospital (City Road Campus)
#> 5  5  NW6 5ED  74  TRUE    Moorfields Eye Hospital (City Road Campus)
#> 6  6 SW17 7DA  76  TRUE Moorfields Eye Centre at St George's Hospital
#>   moorfields_m
#> 1         1171
#> 2         2534
#> 3        14960
#> 4        19554
#> 5         7016
#> 6         1328
add_nearest(patients, moorfields, by = "time", prefix = "moorfields")
#>   id postcode age   pcr                                    moorfields
#> 1  1 EC2M 7NX  59 FALSE    Moorfields Eye Hospital (City Road Campus)
#> 2  2   E1 8GW  66 FALSE    Moorfields Eye Hospital (City Road Campus)
#> 3  3  BR2 7BU  63 FALSE    Moorfields Eye Hospital (City Road Campus)
#> 4  4  HA3 5EZ  77 FALSE    Moorfields Eye Hospital (City Road Campus)
#> 5  5  NW6 5ED  74  TRUE    Moorfields Eye Hospital (City Road Campus)
#> 6  6 SW17 7DA  76  TRUE Moorfields Eye Centre at St George's Hospital
#>   moorfields_min
#> 1             13
#> 2             27
#> 3             67
#> 4             56
#> 5             40
#> 6             20
```
