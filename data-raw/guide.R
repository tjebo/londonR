# Runs data-raw/guide.Rmd and saves the result, with finished maps, as the
# vignette. The vignette then needs no internet to build.
# Edit data-raw/guide.Rmd, not vignettes/londonR.Rmd. Run from the package root:
# Rscript data-raw/guide.R
devtools::load_all(quiet = TRUE)
suppressMessages({ # so that no download messages show in the guide
  london_boundaries("borough")
  london_boundaries("lsoa")
})

out <- file.path(getwd(), "vignettes")
unlink(list.files(out, "^londonR", full.names = TRUE))
knitr::opts_chunk$set(
  comment = "#>", collapse = TRUE, fig.path = "londonR-", dev = "ragg_png",
  dpi = 100, fig.width = 7, fig.height = 5
)
# Detailed maps are much smaller as JPEG. Simple ones stay PNG, which is sharper.
jpeg_map <- function(file, width, height, ...) {
  ragg::agg_jpeg(file, width, height, units = "in", res = 100, quality = 65)
}
# A warning is part of the guide, an error is not.
knitr::opts_chunk$set(error = FALSE)
owd <- setwd(out)
knitr::knit("../data-raw/guide.Rmd", "londonR.Rmd", quiet = TRUE, envir = new.env())
unlink("../data-raw/hospital-distance.png") # written by the ggsave() example
setwd(owd)
