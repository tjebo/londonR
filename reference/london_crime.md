# Crime in London

`london_crime` has the crimes recorded in 12 months, November 2025 to
October 2026, for every LSOA and category. `london_homicides` has
homicides for every borough and year from 2003 to 2025. Both include the
City of London, which has its own police force.

## Usage

``` r
london_crime

london_homicides
```

## Format

Data frames with these columns:

- lsoa21cd, lad26cd:

  LSOA or borough code, see
  [london_areas](https://tjebo.github.io/londonR/reference/london_areas.md).

- name:

  Borough.

- category:

  Type of crime, such as `"burglary"` or `"bicycle_theft"`. The
  categories are those of data.police.uk and add up to all crimes.
  `levels(london_crime$category)` lists them.

- year:

  Calendar year in which the homicide was recorded.

- n:

  Number of crimes or homicide victims, 0 if there were none. For the
  City of London, homicide offences.

- residents:

  Residents in the 2021 census.

64 homicides that the Metropolitan Police did not assign to a borough
are left out.

An object of class `data.frame` with 69916 rows and 4 columns.

An object of class `data.frame` with 759 rows and 5 columns.

## Source

- Crime: [data.police.uk](https://data.police.uk/data/)

- Homicides: [Metropolitan Police homicide dashboard
  data](https://data.london.gov.uk/dataset/2l1w8)

- Homicides in the City of London: [Home Office police recorded crime
  open
  data](https://www.gov.uk/government/statistical-data-sets/police-recorded-crime-and-outcomes-open-data-tables)

Licence: [Open Government Licence
v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).

## Details

For a rate per 1,000 residents, use `1000 * n / residents`. Homicide
rates are usually given per 100,000 residents and year.

## Reading the rates

- Residents are not the people at risk where many others work, shop or
  go out. This distorts central London, and above all the City of
  London: it has about 8,600 residents, so its rates look extremely
  high.

- Residents are from the 2021 census for all years.

- Homicides are rare. Add up several years before you compare boroughs.

- Crimes are placed at a nearby street point to protect privacy, so some
  are in the wrong LSOA. About 0.4% have no location in London and are
  left out.

- Only crimes known to the police are counted.

## Examples

``` r
# Average homicide rate per 100,000 residents and year, 2016 to 2025
recent <- subset(london_homicides, year >= 2016)
rate <- aggregate(n ~ lad26cd + name + residents, recent, sum)
rate$rate <- 1e5 * rate$n / 10 / rate$residents
head(rate[order(-rate$rate), ])
#>      lad26cd           name residents  n     rate
#> 1  E09000001 City of London      8579  7 8.159459
#> 16 E09000014       Haringey    264229 58 2.195066
#> 22 E09000028      Southwark    307609 64 2.080563
#> 6  E09000033    Westminster    204235 40 1.958528
#> 25 E09000022        Lambeth    317675 62 1.951680
#> 29 E09000005          Brent    339832 66 1.942136
if (FALSE) { # interactive()
library(ggplot2)
burglary <- subset(london_crime, category == "burglary")
ggplot(burglary, aes(area_code = lsoa21cd, value = 1000 * n / residents)) +
  geom_london(linewidth = 0)
}
```
