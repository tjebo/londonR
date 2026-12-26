# Rebuilds area_names in R/sysdata.rda: area names by code, so summaries can show names offline.
# Run from the package root after changing boundary_sources():
# Rscript data-raw/area_names.R
devtools::load_all(quiet = TRUE)
src <- boundary_sources()
area_names <- lapply(seq_len(nrow(src)), function(i) {
  b <- london_boundaries(src$geography[i], src$year[i])
  stats::setNames(b$name, b[[src$code[i]]])
})
names(area_names) <- src$code
# imd_data is kept as it is. data-raw/imd.R rebuilds it.
imd_data <- imd_data
save(area_names, imd_data, file = "R/sysdata.rda", compress = "xz", version = 3)
