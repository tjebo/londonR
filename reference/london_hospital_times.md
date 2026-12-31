# Travel times to every hospital in London

Minutes by public transport from every LSOA of 2021 to every hospital in
[london_hospitals](https://tjebo.github.io/londonR/reference/london_places.md),
and to the GP practice in
[london_gps](https://tjebo.github.io/londonR/reference/london_places.md)
that is quickest to reach.
[`add_nearest()`](https://tjebo.github.io/londonR/reference/add_nearest.md)
with `by = "time"` adds them to your data.

## Usage

``` r
london_hospital_times

london_gp_times
```

## Format

Data frames with one row per trip:

- lsoa21cd:

  LSOA code, see
  [london_areas](https://tjebo.github.io/londonR/reference/london_areas.md).

- code:

  Code of the hospital or practice, as in
  [london_hospitals](https://tjebo.github.io/londonR/reference/london_places.md)
  and
  [london_gps](https://tjebo.github.io/londonR/reference/london_places.md).

- minutes:

  Travel time. Trips of more than 3 hours are left out.

An object of class `data.frame` with 4994 rows and 3 columns.

## Source

Calculated from:

- [Department for Transport Bus Open
  Data](https://data.bus-data.dft.gov.uk), which includes Tube, DLR and
  tram. Powered by TfL Open Data. Licence: [Open Government Licence
  v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/)

- [Electronic National Rail
  Timetable](https://www.networkrail.co.uk/industry-and-commercial/the-timetable/electronic-national-rail-timetable/),
  converted by [Planar
  Network](https://github.com/planarnetwork/gb-transit), from data of
  the Rail Delivery Group

- [OpenStreetMap streets by
  Geofabrik](https://download.geofabrik.de/europe/united-kingdom/england/greater-london/index.html), (c)
  OpenStreetMap contributors, [Open Database
  Licence](https://www.openstreetmap.org/copyright)

## How they were calculated

- For Tuesday 12 January 2027, as the median of all departures between 8
  and 9 in the morning, with the
  [r5r](https://CRAN.R-project.org/package=r5r) package.

- Door to door: walking at 4.8 km per hour, waiting and changing are
  included. Where walking all the way is quicker, that is the time.

- With bus, Tube, DLR, tram, Overground, Elizabeth line and National
  Rail.

- From one postcode in each LSOA, its *middle postcode*, to the postcode
  of the hospital or practice. The middle postcode is the active
  postcode closest to the median latitude and median longitude of all
  active postcodes in the LSOA. It is therefore near most homes, unlike
  the geometric centre of the LSOA, which can be in a park. In a few
  LSOAs that postcode could not be connected to the street map, and the
  next closest was used.

## Limits

- **They are for LSOAs, not postcodes.** In a test with 960 postcodes in
  80 LSOAs, 95% of trips took within 5 minutes of the time given for the
  LSOA, which is the time from its middle postcode. A few differed by
  about 20 minutes.

- **They are estimates.** They were compared with the [TfL journey
  planner](https://tfl.gov.uk/plan-a-journey/) for 59 random trips to
  acute and specialist hospitals: they were typically 2 minutes shorter,
  and 92% were within 10 minutes. The largest difference was 15 minutes.

- They follow the timetable. Delays, crowding, lifts and finding the way
  inside a station or hospital are not included, so real trips often
  take longer, and more so for people who walk slowly.

- Other times of day, and weekends, can be very different.

- **Not updated automatically:** they only change with a new version of
  londonR.

## Your own places, days and times

londonR comes with a script that calculates times between any
coordinates, on your own computer. It needs Java and about 450 MB of
downloads. Copy it to your project and change the first part:

`file.copy(system.file("scripts/travel_times.R", package = "londonR"), ".")`

## Comparison with a published study

Verduzco Torres and McArthur (2024) calculated times between all LSOAs
of Great Britain, also with r5r, for a Tuesday morning in November 2021.
For the 771,393 trips to London hospitals in both datasets, the median
time was 69 minutes here and 71 in the study. The correlation was 0.94,
and 85% of trips were within 10 minutes. For the acute hospital that is
quickest to reach, 97% were.

Differences are expected: the study is from before the Elizabeth line,
and its trips end at the centre of the LSOA of the hospital, not at the
hospital. Use the study for places outside London or other services,
such as schools and supermarkets.

## References

Verduzco Torres JR, McArthur DP (2024). [Public transport accessibility
indicators to urban and regional services in Great
Britain](https://pmc.ncbi.nlm.nih.gov/articles/PMC10776568/).
*Scientific Data*, 11, 53. DOI 10.1038/s41597-023-02890-w. [Data on
Zenodo](https://zenodo.org/records/8037156).

## Examples

``` r
# Typical time to each hospital, over all LSOAs
typical <- aggregate(minutes ~ code, london_hospital_times, median)
typical$name <- london_hospitals$name[match(typical$code, london_hospitals$code)]
head(typical[order(typical$minutes), ])
#>      code minutes                                                    name
#> 16  C4M4J      47        University College Hospital Grafton Way Building
#> 111 RRV03      47                         New University College Hospital
#> 52  RJ121      49                                          Guy's Hospital
#> 28  R1H12      50                                        The Royal London
#> 150 RV5FJ      50 Southwark Co-Ordinated Psychological Treatment Services
#> 30  R1HM0      51                                 St Batholomews Hospital
```
