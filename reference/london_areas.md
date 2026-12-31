# London areas and their abbreviations

The areas that londonR can add to postcodes, summarise by and draw.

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

## See also

[`add_geography()`](https://tjebo.github.io/londonR/reference/add_geography.md),
[`summarise_london()`](https://tjebo.github.io/londonR/reference/summarise_london.md),
[`geom_london()`](https://tjebo.github.io/londonR/reference/geom_london.md),
[`london_boundaries()`](https://tjebo.github.io/londonR/reference/london_boundaries.md)
