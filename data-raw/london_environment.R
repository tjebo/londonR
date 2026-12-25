# Rebuilds london_air_quality, london_transport_access, london_weather and
# london_bus_stops. Needs terra. Run from the package root:
# Rscript data-raw/london_environment.R
devtools::load_all(quiet = TRUE)

datastore <- "https://data.london.gov.uk/download/"
air <- paste0(datastore, "2lg5g/7jy/LAEI2022-Concentrations-Data-CSV.zip")
ptal <- paste0(datastore, "24rz6/77d9b319-931e-4090-bf8e-f578938bd352/LSOA2011%20AvPTAI2015.csv")
heathrow <- "https://www.metoffice.gov.uk/pub/data/weather/uk/climate/stationdata/heathrowdata.txt"
naptan <- "https://naptan.api.dft.gov.uk/v1/access-nodes?dataFormat=csv&atcoAreaCodes=490"

# Air quality: mean of all 20 m grid cells in each LSOA ------------------------
zip <- Sys.getenv("LONDONR_AIR_ZIP") # a finished download, to save time
if (!nzchar(zip)) zip <- download(air, ".zip")
lsoa <- london_boundaries("lsoa")
lsoa$id <- seq_len(nrow(lsoa))
london_air_quality <- data.frame(lsoa21cd = lsoa$lsoa21cd)
zones <- NULL
for (p in c(no2 = "NO2", pm25 = "PM25", pm10 = "PM10m")) {
  dir <- tempfile("air-")
  file <- utils::unzip(zip, paste0("CSV/LAEI2022_V1_", p, ".csv"), exdir = dir)
  grid <- terra::rast(as.matrix(utils::read.csv(file, colClasses = "numeric")),
                      type = "xyz", crs = "EPSG:27700")
  unlink(dir, recursive = TRUE)
  if (is.null(zones)) zones <- terra::rasterize(terra::vect(lsoa), grid, field = "id")
  mean <- terra::zonal(grid, zones, "mean", na.rm = TRUE)
  column <- c(NO2 = "no2", PM25 = "pm25", PM10m = "pm10")[[p]]
  london_air_quality[[column]] <- round(mean[[2]][match(lsoa$id, mean[[1]])], 2)
}

# Public transport access ------------------------------------------------------
raw <- utils::read.csv(download(ptal, ".csv"))
london_transport_access <- data.frame(
  lsoa11cd = raw$LSOA2011, ptai = round(raw$AvPTAI2015, 2),
  ptal = factor(raw$PTAL, c("0", "1a", "1b", "2", "3", "4", "5", "6a", "6b"), ordered = TRUE)
)

# Weather ----------------------------------------------------------------------
lines <- readLines(download(heathrow, ".txt"))
lines <- lines[grepl("^ +[0-9]{4} +[0-9]+ ", lines)]
parts <- strsplit(trimws(gsub("[*#]|Provisional", "", lines)), " +")
values <- t(vapply(parts, function(x) suppressWarnings(as.numeric(x[1:7])), numeric(7)))
london_weather <- data.frame(
  month = as.Date(sprintf("%d-%02d-01", as.integer(values[, 1]), as.integer(values[, 2]))),
  temp_max = values[, 3], temp_min = values[, 4], frost_days = as.integer(values[, 5]),
  rain_mm = values[, 6], sun_hours = values[, 7],
  provisional = grepl("Provisional", lines)
)

# Bus stops --------------------------------------------------------------------
raw <- utils::read.csv(download(naptan, ".csv"), colClasses = "character")
raw <- raw[raw$StopType == "BCT" & raw$Status == "active" & nzchar(raw$Longitude), ]
stops <- sf::st_as_sf(
  data.frame(code = raw$ATCOCode, name = raw$CommonName, stop = raw$Indicator,
             long = as.numeric(raw$Longitude), lat = as.numeric(raw$Latitude)),
  coords = c("long", "lat"), crs = 4326
)
boroughs <- london_boundaries("borough")
hit <- sf::st_intersects(sf::st_transform(stops, 27700), boroughs)
stops$lad26cd <- vapply(hit, function(i) if (length(i)) boroughs$lad26cd[i[1]] else NA_character_, "")
london_bus_stops <- stops[!is.na(stops$lad26cd), c("code", "name", "stop", "lad26cd")]
london_bus_stops <- london_bus_stops[order(london_bus_stops$name, london_bus_stops$code), ]
rownames(london_bus_stops) <- NULL

stopifnot(
  !anyNA(london_air_quality), nrow(london_transport_access) == 4835,
  !anyNA(london_transport_access), !anyNA(london_weather$temp_max),
  all(diff(london_weather$month) %in% 28:31),
  nrow(london_bus_stops) > 15000, !anyDuplicated(london_bus_stops$code)
)
for (d in c("london_air_quality", "london_transport_access", "london_weather", "london_bus_stops")) {
  x <- get(d)
  attr(x, "retrieved") <- Sys.Date()
  assign(d, x)
  save(list = d, file = file.path("data", paste0(d, ".rda")), compress = "xz", version = 3)
}
