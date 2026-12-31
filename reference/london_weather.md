# Weather in London since 1948

Monthly records of the Met Office station at Heathrow Airport, in the
west of London. Central London is often warmer, especially at night.

## Usage

``` r
london_weather
```

## Format

A data frame with one row per month:

- month:

  First day of the month.

- temp_max, temp_min:

  Average daily maximum and minimum in degrees Celsius.

- frost_days:

  Days with air frost.

- rain_mm:

  Total rain in millimetres.

- sun_hours:

  Total hours of sunshine.

- provisional:

  `TRUE` if the values may still change.

Values are `NA` if the station did not report them.

## Source

[Met Office historic station
data](https://www.metoffice.gov.uk/research/climate/maps-and-data/historic-station-data).
Licence: [Open Government Licence
v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).

## Details

**Not updated automatically:** the data end in November 2026 and only
change with a new version of londonR. Recent months are provisional and
may be corrected later.

## Examples

``` r
summer <- subset(london_weather, format(month, "%m") %in% c("06", "07", "08"))
year <- as.integer(format(summer$month, "%Y"))
tail(tapply(summer$temp_max, year, mean))
#>     2021     2022     2023     2024     2025     2026 
#> 22.86667 25.80000 23.73333 23.33333 25.46667 27.30000 
```
