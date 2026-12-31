# londonR

**London data. Get it. Map it. Sorted.**

**Included, ready to use offline**

- **All 333,116 London postcodes**, active and terminated, with their
  borough, ward and census areas. Your postcodes never leave your
  computer.
- **Health care:** NHS hospitals and GP practices, and travel times to
  them by public transport.
- **Neighbourhoods:** deprivation (2015, 2019 and 2025), air quality,
  crime and homicides.
- **Transport and weather:** stations, bus stops, public transport
  access, and monthly weather since 1948.

**Downloaded with one line of code**

- **Census 2021:** 19 topics, such as age, ethnicity, religion, general
  health, disability, housing, work and qualifications.
- **Official boundaries** of boroughs, wards and census areas.
- **OpenStreetMap** as a background for your maps.

**Then link and map it:** add area data to your own data by postcode,
summarise it by area, and draw it with ggplot2.

``` r

# install.packages("remotes")
remotes::install_github("tjebo/londonR")
```

**New here?** The
[guide](https://tjebo.github.io/londonR/articles/londonR.html) goes from
patient postcodes to maps with deprivation, air quality and distance to
hospital.

## From postcodes to a map

One ggplot layer finds the areas, summarises and draws:

``` r

library(londonR)
library(ggplot2)

ggplot(example_patients, aes(postcode = postcode, value = pcr)) +  # made-up data
  geom_london(area = "borough", basemap = "osm") +
  scale_fill_viridis_c("PCR (%)", option = "magma", begin = 0.2) +
  theme_void()
```

![Map of London boroughs coloured by the percentage of patients with
PCR, on
OpenStreetMap](https://raw.githubusercontent.com/tjebo/londonR/main/vignettes/londonR-first-map-1.jpg)

Map of London boroughs coloured by the percentage of patients with PCR,
on OpenStreetMap

Leave out `basemap = "osm"` for a plain map, or add
[`basemap_london()`](https://tjebo.github.io/londonR/reference/basemap_london.md)
before your other layers. Facets work as usual, and each one is
summarised separately.

## The numbers behind it

``` r

s <- summarise_london(example_patients, pcr, by = "borough")
s                                                    # a table
plot(s)                                              # a map
autoplot(s, basemap = "osm", title = "PCR rate (%)") # on OpenStreetMap
```

Areas with fewer than 10 values are set to `NA`, with a warning, and
drawn in grey. Change the limit with `min_n`, or leave these areas off
the map with `show_na = FALSE`.

> **Data about people:** 10 is a starting point, not a privacy
> guarantee. Check the minimum group size your data provider or ethics
> approval requires before you share results, and raise `min_n` if
> needed. Rates from small groups are also unreliable.

`by` can be `"borough"`, `"ward"`, `"lsoa"`, `"msoa"`, `"oa"` or a
column of your own. The newest areas are used unless your data already
has area codes; add `year = 2011` for older ones.

| Name | Meaning | In London |
|----|----|----|
| `"borough"` | London boroughs and the City of London | 33 |
| `"ward"` | Electoral ward | 704 |
| `"msoa"` | Middle layer Super Output Area, 5,000–15,000 residents | 1,002 |
| `"lsoa"` | Lower layer Super Output Area, 1,000–3,000 residents | 4,994 |
| `"oa"` | Output Area, 100–625 residents; cannot be drawn on a map | about 26,000 |

See
[`?london_areas`](https://tjebo.github.io/londonR/reference/london_areas.md)
for details.

## Deprivation

``` r

ggplot(london_imd_2025, aes(area_code = lsoa21cd, value = imd_decile)) +
  geom_london(linewidth = 0) +
  scale_fill_viridis_c("IMD decile\n(1 = most\ndeprived)", option = "magma") +
  labs(caption = london_credit()) +
  theme_void()
```

![Map of deprivation deciles for all London
LSOAs](https://raw.githubusercontent.com/tjebo/londonR/main/vignettes/londonR-deprivation-1.jpg)

Map of deprivation deciles for all London LSOAs

`london_imd_2019` and `london_imd_2015` are the earlier ones. All
include income, health, crime and the other parts of the index.

IMD 2025 uses 2021 LSOAs; 2019 and 2015 use 2011 LSOAs. Code columns
carry the year (`lsoa21cd`, `lsoa11cd`), and joining different years is
an error.

For other uses,
[`add_geography()`](https://tjebo.github.io/londonR/reference/add_geography.md)
adds area codes to your data and
[`join_boundaries()`](https://tjebo.github.io/londonR/reference/join_boundaries.md)
joins any table to a map.
[`london_datasets()`](https://tjebo.github.io/londonR/reference/london_datasets.md)
lists everything available. Downloads are kept in
[`london_cache_dir()`](https://tjebo.github.io/londonR/reference/london_cache_dir.md).

## Census, and rates per resident

``` r

london_census_topics()                       # lists topics: age, ethnicity, health, ...
london_census("ethnicity", area = "borough") # gets the data for one of them

# Cases per 1,000 residents aged 65 and over
over_65 <- subset(example_patients, age >= 65)
summarise_london(over_65, TRUE, by = "borough", stat = "rate", ages = c(65, Inf))
```

A rate needs data with all cases in an area, not only the patients of
one hospital.

## Included datasets

These come with the package and work offline. They change only with new
versions of londonR. Each has a help page with its columns, source and
limits, such as
[`?london_crime`](https://tjebo.github.io/londonR/reference/london_crime.md).

| Dataset | What | Areas |
|----|----|----|
| `london_hospitals`, `london_gps` | NHS hospitals, GP practices | points |
| `london_stations`, `london_bus_stops` | Tube, rail, tram and bus | points |
| `london_imd_2025` | Deprivation in 2025 | LSOA 2021 |
| `london_imd_2019`, `london_imd_2015` | Deprivation in 2019 and 2015 | LSOA 2011 |
| `london_air_quality` | NO2, PM2.5 and PM10 in 2022 | LSOA 2021 |
| `london_transport_access` | TfL accessibility index (PTAL) in 2015 | LSOA 2011 |
| `london_hospital_times`, `london_gp_times` | Minutes by public transport to every hospital, and to the quickest GP, in 2027 | LSOA 2021 |
| `london_travel_times` | Minutes to the nearest general hospital and GP in 2019 | LSOA 2011 |
| `london_crime` | 12 months to October 2026, by category | LSOA 2021 |
| `london_homicides` | Yearly, 2003 to 2025 | borough |
| `london_weather` | Monthly at Heathrow since 1948 |  |

``` r

ggplot() + basemap_london() + geom_sf(data = london_hospitals, aes(colour = type))
```

The nearest place to each postcode. By default, this is by distance, in
metres as a straight line:

``` r

acute <- subset(london_hospitals, type == "acute")
patients <- add_nearest(example_patients, acute, prefix = "hospital")

ggplot(patients, aes(postcode = postcode, value = hospital_m / 1000)) +
  geom_london(area = "borough", stat = "median") +
  geom_sf(data = acute, inherit.aes = FALSE, shape = 21, fill = "white", size = 2) +
  scale_fill_viridis_c("Distance (km)", option = "magma", direction = -1) +
  labs(title = "Distance to the nearest acute NHS hospital", caption = london_credit()) +
  theme_void()
```

![Map of the median distance to the nearest acute hospital by borough,
with hospitals as
points](https://raw.githubusercontent.com/tjebo/londonR/main/vignettes/londonR-final-map-1.png)

Map of the median distance to the nearest acute hospital by borough,
with hospitals as points

Or the one that is quickest to reach by public transport, with the
minutes. This currently works only for hospitals and GPs:

``` r

add_nearest(example_patients, acute, by = "time", prefix = "hospital")

# Only certain hospitals
moorfields <- subset(london_hospitals, grepl("Moorfields", name))
add_nearest(example_patients, moorfields, by = "time", prefix = "moorfields")
```

The times are estimates for each LSOA, calculated in advance with
[r5r](https://CRAN.R-project.org/package=r5r) for a Tuesday morning in
January 2027. They agree well with the TfL journey planner and with a
[published study](https://pmc.ncbi.nlm.nih.gov/articles/PMC10776568/) by
Verduzco Torres and McArthur (2024).
[`?london_hospital_times`](https://tjebo.github.io/londonR/reference/london_hospital_times.md)
explains their limits.

For other places, days or times, a script that comes with the package
calculates the times on your own computer, see
[`?add_nearest`](https://tjebo.github.io/londonR/reference/add_nearest.md).

## Data licences

Data are under the [Open Government
Licence](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
Contains OS data © Crown copyright and database right. Contains Royal
Mail data © Royal Mail copyright and database right. Contains National
Statistics data © Crown copyright and database right. Map data, and the
Thames in the logo, © [OpenStreetMap
contributors](https://www.openstreetmap.org/copyright).

Sources, also linked in the help page of each dataset:

- **Postcodes:** [ONS Postcode
  Directory](https://geoportal.statistics.gov.uk/search?q=PRD_ONSPD)
- **Boundaries:** [ONS Open Geography
  Portal](https://geoportal.statistics.gov.uk) and [London Datastore
  boundary files](https://data.london.gov.uk/dataset/20od9)
- **Census:** [ONS Census 2021 on
  Nomis](https://www.nomisweb.co.uk/sources/census_2021)
- **Deprivation:** [English indices of
  deprivation](https://www.gov.uk/government/collections/english-indices-of-deprivation)
- **Stations and bus stops:** [Powered by TfL Open
  Data](https://tfl.gov.uk/info-for/open-data-users/) and [Department
  for Transport NaPTAN data](https://naptan.dft.gov.uk)
- **Hospitals:** [NHS England Estates Returns Information
  Collection](https://digital.nhs.uk/data-and-information/publications/statistical/estates-returns-information-collection)
- **GP practices:** [NHS England Organisation Data
  Service](https://www.odsdatasearchandexport.nhs.uk)
- **Air quality:** [London Atmospheric Emissions Inventory
  2022](https://data.london.gov.uk/dataset/2lg5g)
- **Public transport access:** [Transport for London Public Transport
  Accessibility Levels](https://data.london.gov.uk/dataset/24rz6)
- **Public transport times:** calculated from the [Department for
  Transport Bus Open Data](https://data.bus-data.dft.gov.uk), the
  [Electronic National Rail
  Timetable](https://www.networkrail.co.uk/industry-and-commercial/the-timetable/electronic-national-rail-timetable/)
  (converted by [Planar
  Network](https://github.com/planarnetwork/gb-transit)) and
  [OpenStreetMap streets by
  Geofabrik](https://download.geofabrik.de/europe/united-kingdom/england/greater-london/index.html)
- **Travel times 2019:** [Department for Transport journey time
  statistics](https://www.gov.uk/government/statistical-data-sets/journey-time-statistics-data-tables-jts)
- **Crime:** [data.police.uk](https://data.police.uk/data/)
- **Homicides:** [Metropolitan Police homicide dashboard
  data](https://data.london.gov.uk/dataset/2l1w8) and [Home Office
  police recorded crime open
  data](https://www.gov.uk/government/statistical-data-sets/police-recorded-crime-and-outcomes-open-data-tables)
- **Weather:** [Met Office historic station
  data](https://www.metoffice.gov.uk/research/climate/maps-and-data/historic-station-data)

## Citation

`citation("londonR")` shows how to cite the package. Please also cite
the sources of the data you use. They are linked above and in the help
page of each dataset.

## For maintainers

The postcode lookup is rebuilt with `data-raw/london_postcodes.R`, which
is in the [GitHub
repository](https://github.com/tjebo/londonR/tree/main/data-raw). Users
get new postcodes by updating londonR.
