# Index of Multiple Deprivation for London

The Index of Multiple Deprivation (IMD) combines measures of income,
employment, education, health, crime, housing and living environment for
each Lower layer Super Output Area (LSOA), a small census area, see
[london_areas](https://tjebo.github.io/londonR/reference/london_areas.md).

## Usage

``` r
london_imd_2025

london_imd_2019

london_imd_2015
```

## Format

Data frames with one row per LSOA:

- lsoa21cd, lsoa11cd:

  LSOA code: `lsoa21cd` in `london_imd_2025`, `lsoa11cd` in the earlier
  ones.

- imd_score, imd_rank, imd_decile:

  The overall index.

- income_score, income_rank, income_decile:

  Income deprivation.

- employment_score, employment_rank, employment_decile:

  Employment deprivation.

- education_score, education_rank, education_decile:

  Education, skills and training.

- health_score, health_rank, health_decile:

  Health deprivation and disability.

- crime_score, crime_rank, crime_decile:

  Crime.

- housing_score, housing_rank, housing_decile:

  Barriers to housing and services.

- environment_score, environment_rank, environment_decile:

  Living environment.

- child_income_score, child_income_rank, child_income_decile:

  Children in income-deprived families (IDACI).

- older_income_score, older_income_rank, older_income_decile:

  Income deprivation among older people (IDAOPI).

An object of class `data.frame` with 4994 rows and 31 columns.

An object of class `data.frame` with 4835 rows and 31 columns.

An object of class `data.frame` with 4835 rows and 31 columns.

## Source

- [English indices of deprivation
  2025](https://www.gov.uk/government/statistics/english-indices-of-deprivation-2025)

- [English indices of deprivation
  2019](https://www.gov.uk/government/statistics/english-indices-of-deprivation-2019)

- [English indices of deprivation
  2015](https://www.gov.uk/government/statistics/english-indices-of-deprivation-2015)

Published by the Ministry of Housing, Communities and Local Government.
Licence: [Open Government Licence
v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).

## Details

There is one dataset for each index: 2025 (the newest), 2019 and 2015.
The 2025 index uses LSOAs of 2021, the others LSOAs of 2011, and the
code column is named to match.

Rank 1 and decile 1 are the most deprived. Ranks and deciles compare
each area with all of England, not only London. The scores of the parts
have different units, so compare parts by rank or decile. Scores and
ranks of different years cannot be compared directly.

## Examples

``` r
# Add the deprivation decile to patients
d <- add_geography(head(example_patients), postcode, to = "lsoa")
merge(d, london_imd_2025[c("lsoa21cd", "imd_decile")], all.x = TRUE)
#>    lsoa21cd id postcode age   pcr imd_decile
#> 1 E01000765  3  BR2 7BU  63 FALSE          9
#> 2 E01002234  4  HA3 5EZ  77 FALSE          4
#> 3 E01004295  2   E1 8GW  66 FALSE          2
#> 4 E01004618  6 SW17 7DA  76  TRUE          9
#> 5 E01004710  5  NW6 5ED  74  TRUE          3
#> 6 E01032739  1 EC2M 7NX  59 FALSE          8
if (FALSE) { # interactive()
library(ggplot2)
ggplot(london_imd_2025, aes(area_code = lsoa21cd, value = health_decile)) +
  geom_london(linewidth = 0)
}
```
