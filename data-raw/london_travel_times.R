# Rebuilds london_travel_times. Needs python3 (standard library only).
# Run from the package root: Rscript data-raw/london_travel_times.R
# Tables JTS0506 (hospitals) and JTS0505 (GPs) from
# https://www.gov.uk/government/statistical-data-sets/journey-time-statistics-data-tables-jts
devtools::load_all(quiet = TRUE)

media <- "https://assets.publishing.service.gov.uk/media/"
read_table <- function(url, prefix, name) {
  file <- tempfile(fileext = ".csv")
  ods <- download(paste0(media, url), ".ods")
  stopifnot(system2("python3", c("data-raw/london_travel_times.py", ods, file)) == 0)
  raw <- utils::read.csv(file)
  modes <- c(public_transport = "PTt", cycling = "Cyct", driving = "Cart", walking = "Walkt")
  out <- data.frame(lsoa11cd = raw$LSOA_code, lapply(raw[paste0(prefix, modes)], as.integer))
  names(out)[-1] <- paste0(name, "_", names(modes))
  out
}
london_travel_times <- merge(
  read_table("6182b8f1d3bf7f5605904253/jts0506.ods", "Hosp", "hospital"),
  read_table("6182b8838fa8f52986e61e74/jts0505.ods", "GP", "gp"),
  by = "lsoa11cd"
)
stopifnot(
  setequal(london_travel_times$lsoa11cd, names(area_names$lsoa11cd)),
  !anyNA(london_travel_times), !anyDuplicated(london_travel_times$lsoa11cd)
)
attr(london_travel_times, "retrieved") <- Sys.Date()
save(london_travel_times, file = "data/london_travel_times.rda", compress = "xz", version = 3)
