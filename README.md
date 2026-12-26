# londonR

Get and map data about London in R.

- Assign postcodes to boroughs, wards and census areas **on your own computer**.
  All 333,116 London postcodes, active and terminated, come with the package.
- Look up the Index of Multiple Deprivation (2015, 2019, 2025) offline.
- Download official boundaries once, then reuse them.
- Map the result with ggplot2, optionally on OpenStreetMap.

```r
# install.packages("remotes")
remotes::install_github("tjebo/londonR")
```

**New here?** The
[guide](https://github.com/tjebo/londonR/blob/main/vignettes/londonR.Rmd) goes from
patient postcodes to maps with deprivation, air quality and distance to hospital.

## From postcodes to a map

One ggplot layer finds the areas, summarises and draws:

```r
library(londonR)
library(ggplot2)

ggplot(example_patients, aes(postcode = postcode, value = pcr)) +  # made-up data
  geom_london(area = "borough", stat = "percent") +
  scale_fill_viridis_c("PCR (%)", option = "magma") +
  labs(caption = london_credit()) +
  theme_void()
```

Facets work as usual, and each one is summarised separately. For an OpenStreetMap
background, use `geom_london(basemap = "osm")`, or add `basemap_london()` before
your other layers.

## The numbers behind it

```r
s <- summarise_london(example_patients, pcr, by = "borough")
s                                                    # a table
plot(s)                                              # a map
autoplot(s, basemap = "osm", title = "PCR rate (%)") # on OpenStreetMap
```

Areas with fewer than 10 values are set to `NA`, with a warning, and drawn in
grey. Change the limit with `min_n`, or leave these areas off the map with
`show_na = FALSE`.

> **Data about people:** 10 is a starting point, not a privacy guarantee. Check the
> minimum group size your data provider or ethics approval requires before you
> share results, and raise `min_n` if needed. Rates from small groups are also
> unreliable.

`by` can be `"borough"`, `"ward"`, `"lsoa"`, `"msoa"`, `"oa"` or a column of your
own. The newest areas are used unless your data already has area codes; add
`year = 2011` for older ones.

| Name | Meaning | In London |
|---|---|---|
| `"borough"` | London boroughs and the City of London | 33 |
| `"ward"` | Electoral ward | 704 |
| `"msoa"` | Middle layer Super Output Area, 5,000–15,000 residents | 1,002 |
| `"lsoa"` | Lower layer Super Output Area, 1,000–3,000 residents | 4,994 |
| `"oa"` | Output Area, 100–625 residents; cannot be drawn on a map | about 26,000 |

See `?london_areas` for details.

## Deprivation

```r
ggplot(london_imd, aes(area_code = lsoa21cd, value = imd_decile)) +
  geom_london(linewidth = 0)
```

`london_imd` is the index of 2025. `london_imd_2019` and `london_imd_2015` are the
earlier ones. All include income, health, crime and the other parts of the index.

IMD 2025 uses 2021 LSOAs; 2019 and 2015 use 2011 LSOAs. Code columns carry the
year (`lsoa21cd`, `lsoa11cd`), and joining different years is an error.

For other uses, `add_geography()` adds area codes to your data and
`join_boundaries()` joins any table to a map. `london_datasets()` lists everything available. Downloads are kept in
`london_cache_dir()`.

## Census, and rates per resident

```r
london_census_topics()                       # lists topics: age, ethnicity, health, ...
london_census("ethnicity", area = "borough") # gets the data for one of them

# Cases per 1,000 residents aged 65 and over
over_65 <- subset(example_patients, age >= 65)
summarise_london(over_65, TRUE, by = "borough", stat = "rate", ages = c(65, Inf))
```

A rate needs data with all cases in an area, not only the patients of one hospital.

## Included datasets

These come with the package and work offline. They change only with new versions of
londonR. Each has a help page with its columns, source and limits, such as
`?london_crime`.

| Dataset | What | Areas |
|---|---|---|
| `london_hospitals`, `london_gps` | NHS hospitals, GP practices | points |
| `london_stations`, `london_bus_stops` | Tube, rail, tram and bus | points |
| `london_imd` | Deprivation in 2025 | LSOA 2021 |
| `london_imd_2019`, `london_imd_2015` | Deprivation in 2019 and 2015 | LSOA 2011 |
| `london_air_quality` | NO2, PM2.5 and PM10 in 2022 | LSOA 2021 |
| `london_transport_access` | TfL accessibility index (PTAL) in 2015 | LSOA 2011 |
| `london_crime` | 12 months to October 2026, by category | LSOA 2021 |
| `london_homicides` | Yearly, 2003 to 2025 | borough |
| `london_weather` | Monthly at Heathrow since 1948 | |

```r
ggplot() + basemap_london() + geom_sf(data = london_hospitals, aes(colour = type))
```

Distance in metres, as a straight line, from each postcode to the nearest place:

```r
acute <- subset(london_hospitals, type == "acute")
add_nearest(example_patients, acute, prefix = "hospital")
```

## Data licences

Data are under the Open Government Licence. Contains OS data © Crown copyright
and database right. Contains Royal Mail data © Royal Mail copyright and database
right. Contains National Statistics data © Crown copyright and database right.
Map data © OpenStreetMap contributors. Stations: Powered by TfL Open Data. Hospitals
and GP practices: NHS England. Weather: Met Office. Crime: data.police.uk,
Metropolitan Police and Home Office.

## For maintainers

The postcode lookup is rebuilt with `data-raw/london_postcodes.R`, which is in the
[GitHub repository](https://github.com/tjebo/londonR/tree/main/data-raw). Users
get new postcodes by updating londonR.
