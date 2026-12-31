# Stations, bus stops, hospitals and GP practices in London

Points for maps, as sf objects in WGS84 (EPSG:4326).

## Usage

``` r
london_stations

london_hospitals

london_gps

london_bus_stops
```

## Format

Columns:

- code:

  Official code of the station, site or practice.

- name:

  Name.

- modes:

  Stations: `"tube"`, `"dlr"`, `"overground"`, `"elizabeth-line"`,
  `"tram"`, `"national-rail"`, separated by commas.

- lines:

  Stations: Transport for London lines, separated by commas.

- trust:

  Hospitals: NHS trust.

- type:

  Hospitals: `"acute"`, `"specialist"`, `"community"`, `"mixed"`,
  `"mental_health"` or `"other_inpatient"`.

- stop:

  Bus stops: letter or direction, such as `"Stop Q"` or `"->E"`.

- postcode:

  Hospitals and practices: postcode.

- lad26cd, lsoa21cd:

  Borough and LSOA code, see
  [london_areas](https://tjebo.github.io/londonR/reference/london_areas.md).
  Stations and bus stops have only the borough.

The attribute `retrieved` gives the download date.

An object of class `sf` (inherits from `data.frame`) with 703 rows and 6
columns.

An object of class `sf` (inherits from `data.frame`) with 175 rows and 8
columns.

An object of class `sf` (inherits from `data.frame`) with 1142 rows and
6 columns.

An object of class `sf` (inherits from `data.frame`) with 20025 rows and
5 columns.

## Source

- Stations: [Powered by TfL Open
  Data](https://tfl.gov.uk/info-for/open-data-users/) and [Department
  for Transport NaPTAN data](https://naptan.dft.gov.uk)

- Bus stops: [Department for Transport NaPTAN
  data](https://naptan.dft.gov.uk)

- Hospitals: [NHS England Estates Returns Information Collection
  2025/26](https://digital.nhs.uk/data-and-information/publications/statistical/estates-returns-information-collection)

- GP practices: [NHS England Organisation Data
  Service](https://www.odsdatasearchandexport.nhs.uk)

Contains public sector information licensed under the [Open Government
Licence
v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
Contains OS data (c) Crown copyright and database rights.

## Details

`london_stations` has Tube, DLR, London Overground, Elizabeth line, tram
and other rail stations. Large interchanges appear once per network:
Stratford has separate Tube, DLR and rail entries.

`london_bus_stops` has all active stops marked on the street, one row
per stop, so usually one for each direction.

`london_hospitals` has NHS trust sites with inpatient services, as the
trusts report them for 2025/26. It has no private hospitals or
outpatient clinics. Names are as reported. `london_gps` has the main
sites of active GP practices, not their branches. Both are placed at the
centre of their postcode.

## See also

[`add_nearest()`](https://tjebo.github.io/londonR/reference/add_nearest.md)
for the distance from postcodes to these places.

## Examples

``` r
if (FALSE) { # interactive()
library(ggplot2)
acute <- subset(london_hospitals, type == "acute")
ggplot() +
  basemap_london() +
  geom_sf(data = acute, colour = "red") +
  geom_sf_text(aes(label = name), data = acute, size = 2, vjust = -1)

# Only Tube stations
tube <- london_stations[grepl("tube", london_stations$modes), ]
}
```
