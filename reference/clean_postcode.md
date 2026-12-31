# Tidy up postcodes

Upper case, no stray characters, one space before the last three
characters.

## Usage

``` r
clean_postcode(x)
```

## Arguments

- x:

  Character vector of postcodes.

## Value

Character vector. Values too short or long to be a full postcode become
`NA`.

## Examples

``` r
clean_postcode(c("sw1a1aa", " E1  6AN", "N1"))
#> [1] "SW1A 1AA" "E1 6AN"   NA        
```
