# Draws the logo: man/figures/logo.png (README) and data-raw/logo-sticker.png (print).
# data-raw/thames.rds is the course of the River Thames, © OpenStreetMap contributors.
# Run from the package root: Rscript data-raw/logo.R
devtools::load_all(quiet = TRUE)
library(ggplot2)
library(sf)

dark <- "#15101f"
peach <- "#fcd9a0"

# London in one piece, without the gap that the tidal river leaves
london <- st_transform(london_boundaries("borough"), 27700)
london <- st_union(st_make_valid(st_geometry(london)))
london <- st_buffer(st_buffer(london, 700), -700)

# The Thames as many short pieces, drawn wider towards the east
thames <- st_intersection(readRDS("data-raw/thames.rds"), st_buffer(london, 250))
thames <- st_segmentize(st_cast(thames, "LINESTRING"), 300)
pieces <- do.call(c, lapply(thames, function(line) {
  xy <- unclass(line)[, 1:2, drop = FALSE]
  st_sfc(lapply(seq_len(nrow(xy) - 1), function(i) st_linestring(xy[i:(i + 1), ])), crs = 27700)
}))
east <- (st_coordinates(st_centroid(pieces))[, 1] - 515000) / 40000
thames <- st_union(st_buffer(pieces, 270 + 270 * pmin(1, pmax(0, east))))

# Scale the map to a hexagon with radius 1
box <- st_bbox(london)
centre <- c(mean(box[c(1, 3)]), mean(box[c(2, 4)]))
scale_map <- function(x) {
  st_crs(x) <- NA
  (x - centre) * (1.42 / (box[["xmax"]] - box[["xmin"]])) + c(0, 0.17)
}
hexagon <- function(r) {
  angle <- (90 + 60 * c(0:5, 0)) * pi / 180
  st_sfc(st_polygon(list(cbind(r * cos(angle), r * sin(angle)))))
}

logo <- ggplot() +
  geom_sf(data = hexagon(1), fill = peach, colour = NA) +
  geom_sf(data = hexagon(0.955), fill = dark, colour = NA) +
  geom_sf(data = scale_map(london), fill = "#4a1d6b", colour = peach, linewidth = 0.75) +
  geom_sf(data = scale_map(thames), fill = "#63d2ff", colour = NA) +
  annotate(
    "text", 0, -0.555, label = "londonR", size = 11.8, colour = "white",
    family = "Avenir Next", fontface = "bold"
  ) +
  coord_sf(xlim = c(-0.8661, 0.8661), ylim = c(-1, 1), expand = FALSE, datum = NA) +
  theme_void()

save_logo <- function(file, height) {
  ragg::agg_png(
    file, round(height * 0.8661), height, res = height / 4, background = "transparent"
  )
  print(logo)
  invisible(dev.off())
}
dir.create("man/figures", showWarnings = FALSE)
save_logo("man/figures/logo.png", 556)
save_logo("data-raw/logo-sticker.png", 2400)
