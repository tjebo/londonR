# Map a summary

[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the map.
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
returns it as a ggplot you can add to, and needs
[`library(ggplot2)`](https://ggplot2.tidyverse.org). Both use
[`plot_london()`](https://tjebo.github.io/londonR/reference/plot_london.md)
with boundaries of the matching area and year.

## Usage

``` r
# S3 method for class 'london_summary'
autoplot(object, ..., caption = NULL, show_na = TRUE)

# S3 method for class 'london_summary'
plot(x, ...)
```

## Arguments

- object, x:

  From
  [`summarise_london()`](https://tjebo.github.io/londonR/reference/summarise_london.md).

- ...:

  Passed to
  [`plot_london()`](https://tjebo.github.io/londonR/reference/plot_london.md),
  such as `basemap = "osm"` or `title`.

- caption:

  Defaults to a note on the areas without a value.

- show_na:

  Draw areas without a value, in grey? `FALSE` leaves them out.

## Value

[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
returns a ggplot;
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) returns `x`,
invisibly.

## Examples

``` r
if (FALSE) { # interactive()
s <- summarise_london(example_patients, pcr, by = "borough")
plot(s)

library(ggplot2)
autoplot(s, basemap = "osm", title = "PCR rate (%)")
}
```
