# From patient postcodes to a map of London

This guide starts with a table of patients and ends with maps that show
their outcomes next to deprivation, air quality and distance to
hospital. It takes six short steps.

The first map needs an internet connection, because boundaries are
downloaded once. After that, everything runs offline. **Postcodes never
leave your computer.**

## 1. Start with your data

You need a data frame with one row per patient and a column of full
postcodes. Here we use `example_patients`, which comes with the package.
The patients are made up: postcodes, ages and outcomes are random.

``` r

library(londonR)
library(ggplot2)

head(example_patients)
#>   id postcode age   pcr
#> 1  1 EC2M 7NX  59 FALSE
#> 2  2   E1 8GW  66 FALSE
#> 3  3  BR2 7BU  63 FALSE
#> 4  4  HA3 5EZ  77 FALSE
#> 5  5  NW6 5ED  74  TRUE
#> 6  6 SW17 7DA  76  TRUE
```

`pcr` says whether the patient had the outcome we are interested in,
here posterior capsule rupture, a complication of cataract surgery.

## 2. Make a first map

[`geom_london()`](https://tjebo.github.io/londonR/reference/geom_london.md)
finds the area of each postcode, calculates the percentage of patients
with the outcome and draws the map:

``` r

ggplot(example_patients, aes(postcode = postcode, value = pcr)) +
  geom_london(area = "borough", basemap = "osm") +
  scale_fill_viridis_c("PCR (%)", option = "magma", begin = 0.2) +
  theme_void()
#> ℹ Areas with fewer than 10 values are set to NA and drawn in grey. Change this
#>   with `min_n`.
#> This message is displayed once per session.
```

![Map of London boroughs coloured by PCR rate](londonR-first-map-1.jpg)

Map of London boroughs coloured by PCR rate

Change `area` to `"ward"`, `"msoa"` or `"lsoa"` for smaller areas;
[`?london_areas`](https://tjebo.github.io/londonR/reference/london_areas.md)
explains them. Use `stat = "median"` for numbers such as age.

## 3. Get the numbers

The same calculation as a table:

``` r

by_borough <- summarise_london(example_patients, pcr, by = "borough")
head(by_borough)
#>     lad26cd                 name   n    value suppressed
#> 1 E09000001       City of London  44 4.545455      FALSE
#> 2 E09000002 Barking and Dagenham  95 1.052632      FALSE
#> 3 E09000003               Barnet 193 2.072539      FALSE
#> 4 E09000004               Bexley 147 3.401361      FALSE
#> 5 E09000005                Brent 158 3.164557      FALSE
#> 6 E09000006              Bromley 235 2.127660      FALSE
```

`plot(by_borough)` draws it.

Areas with fewer than 10 patients are set to `NA` and drawn in grey. The
column `suppressed` is `TRUE` for these areas. Count them to see whether
your areas are too small, here for wards:

``` r

wards <- summarise_london(example_patients, pcr, by = "ward")
#> Warning: Set 547 areas with fewer than 10 values to NA.

nrow(wards)            # wards with at least one patient
#> [1] 695
sum(wards$suppressed)  # of these, wards with fewer than 10 patients
#> [1] 547
```

Most wards have too few patients, so a ward map would be mostly grey. If
that happens with your data, choose larger areas instead of lowering
`min_n`.

## 4. Add deprivation

The Index of Multiple Deprivation (IMD) is published for small areas
called LSOAs. Add the LSOA of each patient, then join the index:

``` r

patients <- example_patients |>
  add_geography(postcode, to = c("borough", "lsoa")) |>
  merge(london_imd_2025[c("lsoa21cd", "imd_decile")], by = "lsoa21cd", all.x = TRUE)

patients$deprivation <- cut(
  patients$imd_decile, c(0, 2, 4, 6, 8, 10),
  labels = c("1-2 (most deprived)", "3-4", "5-6", "7-8", "9-10 (least deprived)")
)
aggregate(cbind(patients = 1, pcr) ~ deprivation, patients, sum)
#>             deprivation patients pcr
#> 1   1-2 (most deprived)      757  21
#> 2                   3-4     1646  38
#> 3                   5-6     1039  27
#> 4                   7-8      881  24
#> 5 9-10 (least deprived)      677  25
```

`london_imd_2025` uses LSOAs of 2021. For `london_imd_2019` or
`london_imd_2015`, use
`add_geography(postcode, to = "lsoa", year = 2011)` and join by
`lsoa11cd`. The data also have the parts of the index, such as
`health_decile`.

To see deprivation itself on a map:

``` r

ggplot(london_imd_2025, aes(area_code = lsoa21cd, value = imd_decile)) +
  geom_london(linewidth = 0) +
  scale_fill_viridis_c("IMD decile\n(1 = most\ndeprived)", option = "magma") +
  labs(caption = london_credit()) +
  theme_void()
```

![Map of deprivation deciles for London
LSOAs](londonR-deprivation-1.jpg)

Map of deprivation deciles for London LSOAs

## 5. Add air quality and distance to hospital

Air quality is joined in the same way.
[`add_nearest()`](https://tjebo.github.io/londonR/reference/add_nearest.md)
finds the nearest hospital for each postcode and the distance in metres,
as a straight line:

``` r

acute <- subset(london_hospitals, type == "acute")

patients <- patients |>
  merge(london_air_quality, by = "lsoa21cd", all.x = TRUE) |>
  add_nearest(acute, prefix = "hospital")

head(patients[c("id", "imd_decile", "no2", "hospital", "hospital_m")])
#>     id imd_decile   no2                hospital hospital_m
#> 1 3363          8 31.53          Guy's Hospital       1816
#> 2 3009         10 29.67          Guy's Hospital       1830
#> 3  712          5 30.31        The Royal London       1324
#> 4 3720          5 30.31          Guy's Hospital       1249
#> 5 2708          4 19.90 Newham General Hospital       4112
#> 6 3118          4 19.90 Newham General Hospital       4162
```

With `by = "time"`, it adds the minutes by public transport. This
currently works only for hospitals and GPs. Here to one eye hospital:

``` r

moorfields <- subset(london_hospitals, grepl("Moorfields.*City Road", name))
patients <- add_nearest(patients, moorfields, by = "time", prefix = "moorfields")

summary(patients$moorfields_min)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#>    3.00   35.00   49.00   48.39   61.00  111.00
```

These are estimates for the LSOA of each patient on a weekday morning,
see
[`?london_hospital_times`](https://tjebo.github.io/londonR/reference/london_hospital_times.md).
For other places,
[`?add_nearest`](https://tjebo.github.io/londonR/reference/add_nearest.md)
explains how to calculate your own times.

Now each patient has everything in one row, ready for a table or a
model:

``` r

aggregate(cbind(no2, hospital_m) ~ deprivation, patients, median)
#>             deprivation   no2 hospital_m
#> 1   1-2 (most deprived) 22.62       2337
#> 2                   3-4 22.69       2264
#> 3                   5-6 21.94       2404
#> 4                   7-8 21.99       2264
#> 5 9-10 (least deprived) 19.18       3215
```

## 6. Combine it in one map

Median distance to an acute hospital, with the hospitals as points. The
points need `inherit.aes = FALSE`, because they have no postcode or
value of their own:

``` r

ggplot(patients, aes(postcode = postcode, value = hospital_m / 1000)) +
  geom_london(area = "borough", stat = "median") +
  geom_sf(data = acute, inherit.aes = FALSE, shape = 21, fill = "white", size = 2) +
  scale_fill_viridis_c("Distance (km)", option = "magma", direction = -1) +
  labs(
    title = "Distance to the nearest acute NHS hospital",
    caption = london_credit()
  ) +
  theme_void()
```

![Map of median distance to the nearest acute hospital, with hospitals
as points](londonR-final-map-1.png)

Map of median distance to the nearest acute hospital, with hospitals as
points

``` r


ggsave("hospital-distance.png", width = 7, height = 5, bg = "white")
```

Hospitals outside London are not included, so distances near the border
can be too long.

## Use your own data

Replace `example_patients` with your data frame. The postcode column is
found automatically in
[`summarise_london()`](https://tjebo.github.io/londonR/reference/summarise_london.md)
and
[`add_nearest()`](https://tjebo.github.io/londonR/reference/add_nearest.md)
if it is called `postcode` or similar. If not, name it:
`postcode = my_column`.

If the outcome is not `TRUE`/`FALSE`, say which value to count, such as
`event = "yes"` or `event = 1`.

## Before you share results

- **Privacy:** check which minimum group size your data provider or
  ethics approval requires, and set `min_n` to it. The default of 10 may
  be too low.
- **Chance:** with 10 patients, one event more or less changes the
  percentage by 10 points. Differences between small areas are often
  chance.
- **Areas are not people:** deprivation and air quality describe the
  area a patient lives in, not the patient.
- **Rates per resident** (`stat = "rate"`) only make sense if your data
  include all cases in an area, not only the patients of one hospital.
- **Copyright:** keep the caption with the copyright statement.
  [`london_credit()`](https://tjebo.github.io/londonR/reference/london_credit.md)
  returns it.

## Where to go next

- [`london_datasets()`](https://tjebo.github.io/londonR/reference/london_datasets.md)
  lists all data and how to get it. Every dataset has a help page with
  its columns, source and limits, such as
  [`?london_hospitals`](https://tjebo.github.io/londonR/reference/london_places.md).
- [`london_census_topics()`](https://tjebo.github.io/londonR/reference/london_census_topics.md)
  lists census topics, such as age, ethnicity and health. Get the data
  for a topic with `london_census("ethnicity", area = "borough")`.
- [`?london_crime`](https://tjebo.github.io/londonR/reference/london_crime.md),
  [`?london_transport_access`](https://tjebo.github.io/londonR/reference/london_transport_access.md)
  and
  [`?london_weather`](https://tjebo.github.io/londonR/reference/london_weather.md)
  describe other included data and their limits.
