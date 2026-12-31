# Public transport access in London

How well each LSOA of 2011 was connected to public transport in 2015, as
calculated by Transport for London (TfL).

## Usage

``` r
london_transport_access
```

## Format

A data frame with one row per LSOA:

- lsoa11cd:

  LSOA code of 2011, see
  [london_areas](https://tjebo.github.io/londonR/reference/london_areas.md).

- ptai:

  Public Transport Accessibility Index, average of the LSOA. Higher is
  better.

- ptal:

  The same as a level (PTAL), from `0` and `1a` (worst) to `6b` (best),
  an ordered factor.

## Source

[Transport for London Public Transport Accessibility Levels
2015](https://data.london.gov.uk/dataset/24rz6) on the London Datastore.

## Details

The measure is an index without a unit, not a time or distance. For each
place it combines the walk to nearby stops and stations (bus stops
within 8 minutes, stations within 12) with the average wait, based on
how often services run on a weekday morning. More and closer services
give a higher index. It does not say where the services go, how fast or
crowded they are, or whether they are step-free. The Elizabeth line,
opened in 2022, is not included.

## See also

[`add_nearest()`](https://tjebo.github.io/londonR/reference/add_nearest.md)
for distances to stops and stations today.

## Examples

``` r
if (FALSE) { # interactive()
library(ggplot2)
ggplot(london_transport_access, aes(area_code = lsoa11cd, value = ptal)) +
  geom_london(linewidth = 0)
}
```
