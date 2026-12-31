# Air quality in London

Modelled average concentrations in 2022 for every LSOA of 2021, in
micrograms per cubic metre. Each value is the mean of all 20-metre grid
cells in the LSOA, not weighted by where people live. Levels next to
busy roads are higher.

## Usage

``` r
london_air_quality
```

## Format

A data frame with one row per LSOA:

- lsoa21cd:

  LSOA code, see
  [london_areas](https://tjebo.github.io/londonR/reference/london_areas.md).

- no2:

  Nitrogen dioxide, mainly from traffic and heating.

- pm25, pm10:

  Particles smaller than 2.5 and 10 micrometres.

## Source

[London Atmospheric Emissions Inventory (LAEI)
2022](https://data.london.gov.uk/dataset/2lg5g) by the Greater London
Authority and Transport for London. Licence: Open Government Licence.

## Details

For comparison, the World Health Organization recommended in 2021 that
annual averages stay below 10 for NO2, 5 for PM2.5 and 15 for PM10.

## Examples

``` r
if (FALSE) { # interactive()
library(ggplot2)
ggplot(london_air_quality, aes(area_code = lsoa21cd, value = no2)) +
  geom_london(linewidth = 0)
}
```
