# Census 2021 for London

Gets the data for one of the topics listed by
[`london_census_topics()`](https://tjebo.github.io/londonR/reference/london_census_topics.md).
Downloads a table for all London LSOAs on first use, then reads it from
[`london_cache_dir()`](https://tjebo.github.io/londonR/reference/london_cache_dir.md).

## Usage

``` r
london_census(topic, area = "lsoa", detail = FALSE, refresh = FALSE)
```

## Source

[Office for National Statistics Census 2021 on
Nomis](https://www.nomisweb.co.uk/sources/census_2021).
[`london_datasets()`](https://tjebo.github.io/londonR/reference/london_datasets.md)
links to the page of each table. Licence: [Open Government Licence
v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).

## Arguments

- topic:

  A topic from
  [`london_census_topics()`](https://tjebo.github.io/londonR/reference/london_census_topics.md),
  such as `"ethnicity"`.

- area:

  `"lsoa"`, `"msoa"` or `"borough"`, see
  [london_areas](https://tjebo.github.io/londonR/reference/london_areas.md).
  The census uses 2021 areas.

- detail:

  Some tables have groups and subgroups, such as
  `"Asian, Asian British or Asian Welsh"` and `"...: Indian"`. `FALSE`
  returns the groups, `TRUE` the subgroups. Both add up to the total.

- refresh:

  Download again?

## Value

A data frame with one row per area and category: the area code, `name`,
`category`, `n`, `total` (all people or households in the area) and
`percent`.

## Details

Results for boroughs and MSOAs are sums of LSOAs. The Office for
National Statistics (ONS) slightly changes small counts to protect
people, so sums can differ a little from published totals.

## Examples

``` r
if (FALSE) { # interactive()
# Choose a topic, then get its data
london_census_topics()
london_census("ethnicity", area = "borough")

library(ggplot2)
health <- london_census("health", area = "msoa")
ggplot(health, aes(area_code = msoa21cd, value = percent)) +
  geom_london(linewidth = 0) +
  facet_wrap(~category)
}
```
