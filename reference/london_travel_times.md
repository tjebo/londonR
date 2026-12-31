# Travel times to hospitals and GPs in London

Minutes from each LSOA of 2011 to the nearest general hospital and the
nearest GP practice in 2019, by public transport, bike, car and on foot.
Calculated by the Department for Transport for a Tuesday morning in
October, between 7 and 10 am.

## Usage

``` r
london_travel_times
```

## Format

A data frame with one row per LSOA. All times are in minutes.

- lsoa11cd:

  LSOA code of 2011, see
  [london_areas](https://tjebo.github.io/londonR/reference/london_areas.md).

- hospital_public_transport, hospital_cycling, hospital_driving,
  hospital_walking:

  To the nearest general hospital.

- gp_public_transport, gp_cycling, gp_driving, gp_walking:

  To the nearest GP practice.

## Source

[Department for Transport journey time
statistics](https://www.gov.uk/government/statistical-data-sets/journey-time-statistics-data-tables-jts),
tables JTS0506 (hospitals) and JTS0505 (GPs). [Official notes and
definitions](https://www.gov.uk/government/publications/journey-time-statistics-guidance/journey-time-statistics-notes-and-definitions-2019).
Licence: [Open Government Licence
v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).

## What to know before using it

- **Specialist hospitals are not included.** The list has only large
  general NHS hospitals. Eye, maternity, orthopaedic, heart and
  neurology hospitals were left out, so it differs from
  [london_hospitals](https://tjebo.github.io/londonR/reference/london_places.md).

- The nearest hospital may not be the one patients go to.

- Times are averages of the households in an LSOA, not of single
  postcodes.

- Public transport times include walking all the way where that is
  quicker.

- 5 minutes were added to every trip by car and bike for parking, and to
  trips by public transport for catching the first service. So for short
  trips, walking can look faster than driving.

- They are from before the Elizabeth line, which opened in 2022.

- 120 means 120 minutes or more.

For newer times by public transport, and for any NHS hospital in London
including specialist ones, use
[`add_nearest()`](https://tjebo.github.io/londonR/reference/add_nearest.md)
with `by = "time"`.

## See also

[`add_nearest()`](https://tjebo.github.io/londonR/reference/add_nearest.md)
for the distance or travel time from each postcode.

## Examples

``` r
# Add the travel time to patients. It uses LSOAs of 2011.
d <- add_geography(head(example_patients), postcode, to = "lsoa", year = 2011)
merge(d, london_travel_times[c("lsoa11cd", "hospital_public_transport")], all.x = TRUE)
#>    lsoa11cd id postcode age   pcr hospital_public_transport
#> 1 E01000765  3  BR2 7BU  63 FALSE                        23
#> 2 E01002234  4  HA3 5EZ  77 FALSE                        31
#> 3 E01004295  2   E1 8GW  66 FALSE                        18
#> 4 E01004618  6 SW17 7DA  76  TRUE                        19
#> 5 E01004710  5  NW6 5ED  74  TRUE                        16
#> 6 E01032739  1 EC2M 7NX  59 FALSE                        14
if (FALSE) { # interactive()
library(ggplot2)
ggplot(london_travel_times, aes(area_code = lsoa11cd, value = hospital_public_transport)) +
  geom_london(linewidth = 0)
}
```
