# Join data to boundaries

Keeps every area on the map, and warns when codes in `data` have no
boundary, which usually means the two are from different years.

## Usage

``` r
join_boundaries(data, boundaries, by = NULL)
```

## Arguments

- data:

  A data frame with one row per area.

- boundaries:

  From
  [`london_boundaries()`](https://tjebo.github.io/londonR/reference/london_boundaries.md).

- by:

  Code column in both. Found automatically if they share one. Use
  `c(lad11cd = "lad26cd")` if the names differ (data on the left).

## Value

`boundaries` with the columns of `data` added.

## Examples

``` r
if (FALSE) { # interactive()
join_boundaries(london_imd_2025, london_boundaries("lsoa"))
}
```
