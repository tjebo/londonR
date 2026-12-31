# Summarise a value for each London area

Finds the area of every postcode, on your own computer, and summarises a
column for each area. The result can be drawn with
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) or
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html),
see
[`autoplot.london_summary()`](https://tjebo.github.io/londonR/reference/autoplot.london_summary.md).
To summarise inside a ggplot, use
[`geom_london()`](https://tjebo.github.io/londonR/reference/geom_london.md).

## Usage

``` r
summarise_london(
  data,
  value,
  by = "borough",
  stat = c("percent", "median", "mean", "rate"),
  event = NULL,
  min_n = 10,
  year = NULL,
  per = 1000,
  ages = NULL,
  postcode = NULL
)
```

## Arguments

- data:

  A data frame, one row per case.

- value:

  Column to summarise. Missing values are left out. For a rate of all
  rows, such as patients per 1,000 residents, use `TRUE`.

- by:

  The area: `"borough"`, `"ward"`, `"lsoa"`, `"msoa"` or `"oa"`,
  explained under Areas. If `data` already has such a column, such as
  `wd11cd` for wards, it is used. Otherwise areas are looked up from the
  postcodes. You can also give a column of your own, such as
  `by = my_area`.

- stat:

  `"percent"`, `"median"`, `"mean"` or `"rate"`: events per 1,000
  residents in the 2021 census, see Rates.

- event:

  For `"percent"` and `"rate"`: the value to count. Not needed if
  `value` is `TRUE`/`FALSE`.

- min_n:

  In areas with fewer non-missing values, `n` and `value` are set to
  `NA`, with a warning. Maps draw these areas in grey. A message states
  the default of 10 the first time it is used in a session.

- year:

  Year of the areas, such as 2011. By default, the year of the column in
  `data`, or else the newest (wards 2026, others 2021). If `data` has
  several years, the newest is used with a warning.

- per:

  For `"rate"`: per how many residents.

- ages:

  For `"rate"`: count only residents of these ages, such as
  `c(65, Inf)`. Must match five-year bands (0-4, 5-9, ... 85 and over).
  Your data are not filtered, so include only cases of the same ages.

- postcode:

  Column holding full postcodes. Found automatically if exactly one
  column is called `postcode`, `post_code`, `Postcode`, `pcd` or
  similar.

## Value

A data frame of class `london_summary` with one row per area that has
data: the area code, `name` (if known), `n`, `value` and `suppressed`.
Rates also have `residents`.

## Rates

A rate is only meaningful if the data contain all cases in an area.
Patients of one hospital do not: areas further away look healthier only
because their patients go elsewhere. Rates are not adjusted for age, and
need boroughs, or LSOAs or MSOAs of 2021.

## Small numbers

The default `min_n` of 10 is a starting point, not a privacy guarantee.
For data about people, check the minimum group size your data provider,
ethics approval or organisation requires before you share a table or
map, and raise `min_n` if needed. Small groups can make people
identifiable.

Small groups also give unreliable results: with 10 cases, one event more
or less changes a rate by 10 percentage points, so differences between
areas can easily be chance.

## Areas

From largest to smallest, on average:

- `"borough"`: the 32 London boroughs and the City of London. Officially
  local authority districts (LAD).

- `"ward"`: electoral ward, the area that elects borough councillors.
  London has 704. Ward boundaries change more often than the others.

- `"msoa"`: Middle layer Super Output Area, a group of neighbouring
  LSOAs, usually with 5,000 to 15,000 residents. London has 1,002.

- `"lsoa"`: Lower layer Super Output Area, a group of neighbouring OAs,
  usually with 1,000 to 3,000 residents. London has 4,994. The Index of
  Multiple Deprivation (IMD) is published for LSOAs.

- `"oa"`: Output Area, the smallest census area, usually with 100 to 625
  residents. London has about 26,000. OAs can be added to data and
  summarised by, but not drawn, because londonR has no boundaries for
  them.

OAs, LSOAs and MSOAs were made for the census and are revised with each
one. LSOAs and MSOAs come in a 2011 and a 2021 version. Wards are
available for 2011 and 2026, and OAs for 2021 only. Counts are for the
newest version.

## Examples

``` r
summarise_london(example_patients, pcr, by = "borough")
#> ℹ Areas with fewer than 10 values are set to NA and drawn in grey. Change this
#>   with `min_n`.
#> This message is displayed once per session.
#>      lad26cd                   name   n     value suppressed
#> 1  E09000001         City of London  44 4.5454545      FALSE
#> 2  E09000002   Barking and Dagenham  95 1.0526316      FALSE
#> 3  E09000003                 Barnet 193 2.0725389      FALSE
#> 4  E09000004                 Bexley 147 3.4013605      FALSE
#> 5  E09000005                  Brent 158 3.1645570      FALSE
#> 6  E09000006                Bromley 235 2.1276596      FALSE
#> 7  E09000007                 Camden 245 3.6734694      FALSE
#> 8  E09000008                Croydon 180 2.2222222      FALSE
#> 9  E09000009                 Ealing 165 1.2121212      FALSE
#> 10 E09000010                Enfield 173 4.6242775      FALSE
#> 11 E09000011              Greenwich 130 3.0769231      FALSE
#> 12 E09000012                Hackney 106 0.9433962      FALSE
#> 13 E09000013 Hammersmith and Fulham 113 0.8849558      FALSE
#> 14 E09000014               Haringey 116 2.5862069      FALSE
#> 15 E09000015                 Harrow 125 4.8000000      FALSE
#> 16 E09000016               Havering 146 2.0547945      FALSE
#> 17 E09000017             Hillingdon 179 3.9106145      FALSE
#> 18 E09000018               Hounslow 140 2.1428571      FALSE
#> 19 E09000019              Islington 169 1.1834320      FALSE
#> 20 E09000020 Kensington and Chelsea 122 1.6393443      FALSE
#> 21 E09000021   Kingston upon Thames  94 6.3829787      FALSE
#> 22 E09000022                Lambeth 161 2.4844720      FALSE
#> 23 E09000023               Lewisham 138 2.8985507      FALSE
#> 24 E09000024                 Merton  96 5.2083333      FALSE
#> 25 E09000025                 Newham 128 2.3437500      FALSE
#> 26 E09000026              Redbridge 135 6.6666667      FALSE
#> 27 E09000027   Richmond upon Thames 118 3.3898305      FALSE
#> 28 E09000028              Southwark 216 1.3888889      FALSE
#> 29 E09000029                 Sutton 118 0.8474576      FALSE
#> 30 E09000030          Tower Hamlets 169 2.3668639      FALSE
#> 31 E09000031         Waltham Forest 119 0.8403361      FALSE
#> 32 E09000032             Wandsworth 187 2.6737968      FALSE
#> 33 E09000033            Westminster 340 2.6470588      FALSE
summarise_london(example_patients, age, by = "borough", stat = "median")
#>      lad26cd                   name   n value suppressed
#> 1  E09000001         City of London  44  71.0      FALSE
#> 2  E09000002   Barking and Dagenham  95  69.0      FALSE
#> 3  E09000003                 Barnet 193  71.0      FALSE
#> 4  E09000004                 Bexley 147  72.0      FALSE
#> 5  E09000005                  Brent 158  72.0      FALSE
#> 6  E09000006                Bromley 235  71.0      FALSE
#> 7  E09000007                 Camden 245  72.0      FALSE
#> 8  E09000008                Croydon 180  71.0      FALSE
#> 9  E09000009                 Ealing 165  72.0      FALSE
#> 10 E09000010                Enfield 173  72.0      FALSE
#> 11 E09000011              Greenwich 130  74.0      FALSE
#> 12 E09000012                Hackney 106  72.0      FALSE
#> 13 E09000013 Hammersmith and Fulham 113  71.0      FALSE
#> 14 E09000014               Haringey 116  72.0      FALSE
#> 15 E09000015                 Harrow 125  72.0      FALSE
#> 16 E09000016               Havering 146  70.0      FALSE
#> 17 E09000017             Hillingdon 179  72.0      FALSE
#> 18 E09000018               Hounslow 140  72.0      FALSE
#> 19 E09000019              Islington 169  72.0      FALSE
#> 20 E09000020 Kensington and Chelsea 122  72.0      FALSE
#> 21 E09000021   Kingston upon Thames  94  74.0      FALSE
#> 22 E09000022                Lambeth 161  72.0      FALSE
#> 23 E09000023               Lewisham 138  73.5      FALSE
#> 24 E09000024                 Merton  96  73.0      FALSE
#> 25 E09000025                 Newham 128  72.0      FALSE
#> 26 E09000026              Redbridge 135  72.0      FALSE
#> 27 E09000027   Richmond upon Thames 118  72.0      FALSE
#> 28 E09000028              Southwark 216  71.0      FALSE
#> 29 E09000029                 Sutton 118  72.0      FALSE
#> 30 E09000030          Tower Hamlets 169  71.0      FALSE
#> 31 E09000031         Waltham Forest 119  71.0      FALSE
#> 32 E09000032             Wandsworth 187  71.0      FALSE
#> 33 E09000033            Westminster 340  73.0      FALSE
```
