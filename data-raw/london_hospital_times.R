# Rebuilds london_hospital_times and london_gp_times: minutes by public transport
# from every LSOA. Takes about 20 minutes and 4 GB of disk space, and needs
# install.packages(c("r5r", "rJavaEnv", "data.table", "zip")).
# Run from the package root: Rscript data-raw/london_hospital_times.R
#
# To update, choose a Tuesday in school term from the next weeks: timetables only
# cover the near future. Then update the date and the test results in R/data.R.
#
# Permission: the Rail Delivery Group confirmed by email on 29 December 2026 (reference
# 1/1849674) that the National Rail timetable is available for anyone to use. They
# recommend citing the Electronic National Rail Timetable (eNRT) as the source.
options(java.parameters = "-Xmx8G")
devtools::load_all(quiet = TRUE)

date <- as.Date("2027-01-12")

# The functions are those of the script for users.
script <- parse("inst/scripts/travel_times.R")
for (e in as.list(script)) {
  if (is.call(e) && identical(e[[1]], as.name("<-")) && is.call(e[[3]]) &&
      identical(e[[3]][[1]], as.name("function"))) eval(e)
}

if (!nzchar(Sys.getenv("JAVA_HOME"))) rJavaEnv::use_java(21)

folder <- Sys.getenv("LONDONR_NETWORK_DIR") # a finished network, to save time
if (!nzchar(folder)) folder <- tempfile("network-")
network <- prepare_network(folder, date)

# From: the active postcode closest to the middle of all active postcodes in the
# LSOA, so that trips start where people live, not in a park.
p <- london_postcodes[london_postcodes$active & !is.na(london_postcodes$lsoa21cd), ]
middle <- function(x) stats::ave(x, p$lsoa21cd, FUN = stats::median)
off <- ((p$long - middle(p$long)) * cos(51.5 * pi / 180))^2 + (p$lat - middle(p$lat))^2
p <- p[order(p$lsoa21cd, off), ]
lsoas <- names(area_names$lsoa21cd)
stopifnot(setequal(p$lsoa21cd, lsoas))

places <- function(x) {
  xy <- sf::st_coordinates(x)
  data.frame(id = x$code, lon = xy[, 1], lat = xy[, 2])
}
to <- rbind(places(london_hospitals), places(london_gps))
stopifnot(!anyDuplicated(to$id))

# Median of all departures between 8 and 9 in the morning.
travel <- function(p) {
  parts <- split(p, ceiling(seq_len(nrow(p)) / 1000))
  do.call(rbind, lapply(parts, function(part) {
    from <- data.frame(id = part$lsoa21cd, lon = part$long, lat = part$lat)
    travel_times(network, from, to, date, "08:00")
  }))
}
# A few postcodes are on streets that are not connected on the map. Then the next
# closest postcode is used.
times <- NULL
for (round in 1:10) {
  left <- p[!p$lsoa21cd %in% times$from, ]
  if (!nrow(left)) break
  message(length(unique(left$lsoa21cd)), " LSOAs to do")
  nth <- stats::ave(seq_len(nrow(left)), left$lsoa21cd, FUN = seq_along)
  times <- rbind(times, travel(left[nth == min(round, max(nth)), ]))
}
raw <- Sys.getenv("LONDONR_TIMES_RDS") # keeps the result if a check below fails
if (nzchar(raw)) saveRDS(times, raw)
names(times) <- c("lsoa21cd", "code", "minutes")
times$minutes <- pmax(as.integer(times$minutes), 1L)

is_hospital <- times$code %in% london_hospitals$code
london_hospital_times <- times[is_hospital, ]
london_hospital_times <- london_hospital_times[
  order(london_hospital_times$code, london_hospital_times$lsoa21cd), ]
london_gp_times <- times[!is_hospital, ]
london_gp_times <- london_gp_times[order(london_gp_times$lsoa21cd, london_gp_times$minutes), ]
london_gp_times <- london_gp_times[!duplicated(london_gp_times$lsoa21cd), ]
all <- length(lsoas) * nrow(london_hospitals)
message(sprintf("%d of %d trips to hospitals found", nrow(london_hospital_times), all))
stopifnot(
  nrow(london_hospital_times) > 0.99 * all, nrow(london_gp_times) == length(lsoas),
  !anyNA(london_hospital_times), !anyNA(london_gp_times)
)
for (d in c("london_hospital_times", "london_gp_times")) {
  x <- get(d)
  rownames(x) <- NULL
  attr(x, "timetable") <- date
  assign(d, x)
  save(list = d, file = file.path("data", paste0(d, ".rda")), compress = "xz", version = 3)
}
