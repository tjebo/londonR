# Rebuilds R/sysdata.rda: area names by code, so summaries can show names offline.
# Run from the package root after changing boundary_sources():
# Rscript data-raw/area_names.R
devtools::load_all(quiet = TRUE)
src <- boundary_sources()
area_names <- lapply(seq_len(nrow(src)), function(i) {
  b <- london_boundaries(src$geography[i], src$year[i])
  stats::setNames(b$name, b[[src$code[i]]])
})
names(area_names) <- src$code
save(area_names, file = "R/sysdata.rda", compress = "xz", version = 3)
