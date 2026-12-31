# Downloaded files

Boundaries, census tables and map tiles are downloaded once and kept in
`london_cache_dir()`, the standard folder R has for this. Nothing is
saved until you use a function that needs a download, and nothing is
saved anywhere else. Set `options(londonR.cache_dir = "...")` to move
the folder.

## Usage

``` r
london_cache_dir()

london_cache_clear()
```

## Value

`london_cache_dir()` returns a path; `london_cache_clear()` returns the
deleted files, invisibly.

## Details

Files that a new version of londonR no longer uses, and map tiles older
than half a year, are deleted automatically. `london_cache_clear()`
deletes all files londonR saved there.

## Examples

``` r
london_cache_dir()
#> [1] "/home/runner/.cache/R/londonR"
```
