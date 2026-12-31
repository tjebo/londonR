# Add boroughs, wards or census areas to data containing postcodes

Matching uses
[london_postcodes](https://tjebo.github.io/londonR/reference/london_postcodes.md)
which is the postcode lookup included in this package. No postcode
leaves your computer.

## Usage

``` r
add_geography(
  data,
  postcode,
  to = c("borough", "ward", "lsoa"),
  year = NULL,
  coords = FALSE
)
```

## Arguments

- data:

  A data frame.

- postcode:

  Column holding full postcodes, in any common format.

- to:

  Areas to add: any of `"borough"`, `"ward"`, `"lsoa"`, `"msoa"` and
  `"oa"`, explained under Areas.

- year:

  Year of the areas. Defaults to the newest: 2026 for wards, 2021 for
  LSOAs, MSOAs and OAs. Use 2011 for older wards, LSOAs and MSOAs, for
  example to join IMD 2019. To mix years, name them: `c(lsoa = 2011)`
  changes only the LSOAs. Borough codes are the same in every year.

- coords:

  Also add `lat` and `long`?

## Value

`data` with one code column per area, such as `lad26cd`. Postcodes that
are not in London get `NA`, with a warning.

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

## Column names

Code columns follow the Office for National Statistics: the area, the
year and `cd` for code. `lsoa21cd` is the code of a 2021 LSOA, `wd11cd`
of a 2011 ward and `lad26cd` of a borough (LAD) in 2026.

## Examples

``` r
add_geography(head(example_patients), postcode, to = c("borough", "lsoa"))
#>   id postcode age   pcr   lad26cd  lsoa21cd
#> 1  1 EC2M 7NX  59 FALSE E09000001 E01032739
#> 2  2   E1 8GW  66 FALSE E09000030 E01004295
#> 3  3  BR2 7BU  63 FALSE E09000006 E01000765
#> 4  4  HA3 5EZ  77 FALSE E09000015 E01002234
#> 5  5  NW6 5ED  74  TRUE E09000033 E01004710
#> 6  6 SW17 7DA  76  TRUE E09000032 E01004618
add_geography(head(example_patients), postcode, to = "lsoa", year = 2011)
#>   id postcode age   pcr  lsoa11cd
#> 1  1 EC2M 7NX  59 FALSE E01032739
#> 2  2   E1 8GW  66 FALSE E01004295
#> 3  3  BR2 7BU  63 FALSE E01000765
#> 4  4  HA3 5EZ  77 FALSE E01002234
#> 5  5  NW6 5ED  74  TRUE E01004710
#> 6  6 SW17 7DA  76  TRUE E01004618
```
