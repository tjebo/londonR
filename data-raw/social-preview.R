# Picture that GitHub shows when the link to the repository is shared (1280 x 640).
# Upload it by hand: GitHub > Settings > General > Social preview.
# Run from the package root: Rscript data-raw/social-preview.R
devtools::load_all(quiet = TRUE)
library(ggplot2)

map <- merge(london_boundaries("lsoa"), london_imd_2025, by = "lsoa21cd")
map <- sf::st_transform(map, 27700)
dark <- "#15101f"

plot <- ggplot(map) +
  geom_sf(aes(fill = imd_decile), colour = NA) +
  scale_fill_viridis_c(option = "magma", begin = 0.22, guide = "none") +
  theme_void() +
  theme(plot.background = element_rect(fill = dark, colour = NA))

ragg::agg_png("data-raw/social-preview.png", 1280, 640, background = dark)
grid::grid.newpage()
print(plot, vp = grid::viewport(x = 0.685, y = 0.52, width = 0.62, height = 0.94))
write <- function(text, y, size, colour = "white", face = "bold") {
  grid::grid.text(
    text, x = grid::unit(64, "native"), y = y, just = c("left", "centre"),
    vp = grid::viewport(xscale = c(0, 1280)),
    gp = grid::gpar(fontsize = size, col = colour, fontface = face, fontfamily = "Avenir Next")
  )
}
write("londonR", 0.70, 92)
write("London data.", 0.50, 42, "#fcd9a0")
write("Get it. Map it. Sorted.", 0.41, 42, "#fcd9a0")
write("An R package", 0.29, 28, "#b9aecb", "plain")
write(london_credit(), 0.05, 13, "#8d82a3", "plain")
invisible(dev.off())
