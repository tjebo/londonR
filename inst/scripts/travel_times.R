# Travel times by public transport between your own places in London
#
# Copy this file to your project, change part 1 and run it:
# file.copy(system.file("scripts/travel_times.R", package = "londonR"), ".")
#
# Everything is calculated on your computer with the r5r package. Postcodes and
# coordinates are not sent anywhere. The first run downloads about 450 MB (street map
# and timetables), needs about 4 GB of free disk space while it works, and takes a
# few minutes. Later runs with the same folder and date start quickly.
#
# Install once: install.packages(c("r5r", "rJavaEnv", "data.table", "zip"))
# Java 21 is also needed. If you do not have it, rJavaEnv downloads it and asks first.

# 1. Change this --------------------------------------------------------------

options(java.parameters = "-Xmx8G") # memory for Java, before r5r is loaded
library(londonR)

# Folder for the street map and timetables. Use a new folder for another date.
folder <- "london-network"

# A day in the next weeks: timetables only cover the near future. Avoid holidays.
# Here the first Tuesday in two weeks or later. For a fixed day: as.Date("2027-01-12")
date <- Sys.Date() + 14
date <- date + (2 - as.POSIXlt(date)$wday) %% 7
time <- "08:00" # the result is the median of all departures in the hour from here

# From: one row per start, with id, lon and lat. Here from postcodes.
postcodes <- unique(head(example_patients$postcode, 100))
row <- match(clean_postcode(postcodes), london_postcodes$postcode)
from <- data.frame(
  id = postcodes, lon = london_postcodes$long[row], lat = london_postcodes$lat[row]
)
from <- from[!is.na(from$lon), ]

# To: any coordinates, in the same format.
to <- data.frame(
  id = c("Moorfields City Road", "My clinic"),
  lon = c(-0.0899, -0.1246),
  lat = c(51.5273, 51.5007)
)
# Or places from londonR:
# gps <- london_gps[london_gps$lad26cd == "E09000022", ]
# to <- data.frame(id = gps$code, lon = sf::st_coordinates(gps)[, 1], lat = sf::st_coordinates(gps)[, 2])

# 2. Functions ----------------------------------------------------------------

# Trims a timetable in GTFS format to one day in London, which makes it about a
# hundred times smaller. Returns the number of trips.
trim_gtfs <- function(zip, out, date, box) {
  dir <- tempfile("londonR-gtfs-")
  on.exit(unlink(dir, recursive = TRUE))
  # The timetables are too large for R's own unzip on some systems.
  utils::unzip(zip, exdir = dir, unzip = if (nzchar(Sys.which("unzip"))) "unzip" else "internal")
  read <- function(name, columns) {
    file <- file.path(dir, paste0(name, ".txt"))
    if (!file.exists(file)) return(NULL)
    have <- names(data.table::fread(file, nrows = 0))
    data.table::fread(
      file, select = intersect(columns, have), colClasses = "character",
      data.table = FALSE, showProgress = FALSE, encoding = "UTF-8"
    )
  }
  day <- format(date, "%Y%m%d")
  weekday <- c("sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday")
  weekday <- weekday[as.POSIXlt(date)$wday + 1]
  calendar <- read("calendar", c("service_id", weekday, "start_date", "end_date"))
  service <- calendar$service_id[
    calendar[[weekday]] == "1" & calendar$start_date <= day & calendar$end_date >= day
  ]
  changes <- read("calendar_dates", c("service_id", "date", "exception_type"))
  changes <- changes[changes$date == day, ]
  service <- setdiff(service, changes$service_id[changes$exception_type == "2"])
  service <- union(service, changes$service_id[changes$exception_type == "1"])

  trips <- read("trips", c("route_id", "service_id", "trip_id", "direction_id"))
  trips <- trips[trips$service_id %in% service, ]
  stops <- read("stops", c("stop_id", "stop_name", "stop_lat", "stop_lon", "location_type", "parent_station"))
  lat <- as.numeric(stops$stop_lat)
  lon <- as.numeric(stops$stop_lon)
  inside <- !is.na(lat) & lon >= box[["xmin"]] & lon <= box[["xmax"]] &
    lat >= box[["ymin"]] & lat <= box[["ymax"]]
  stops <- stops[inside, ]
  if (!is.null(stops$parent_station)) {
    stops$parent_station[!stops$parent_station %in% stops$stop_id] <- ""
  }

  times <- read("stop_times", c(
    "trip_id", "arrival_time", "departure_time", "stop_id", "stop_sequence",
    "pickup_type", "drop_off_type"
  ))
  times <- times[times$trip_id %in% trips$trip_id & times$stop_id %in% stops$stop_id, ]
  used <- names(which(table(times$trip_id) > 1))
  times <- times[times$trip_id %in% used, ]
  trips <- trips[trips$trip_id %in% used, ]
  if (!nrow(trips)) return(0L)
  trips$service_id <- "day"

  routes <- read("routes", c("route_id", "agency_id", "route_short_name", "route_long_name", "route_type"))
  routes <- routes[routes$route_id %in% trips$route_id, ]
  # Extended types for trains, coaches and rail replacement buses.
  type <- as.integer(routes$route_type)
  type[type >= 100 & type < 200] <- 2L
  type[type >= 200 & type < 300 | type >= 700 & type < 800] <- 3L
  routes$route_type <- type

  all_days <- stats::setNames(as.list(rep("1", 7)), c(weekday, setdiff(c(
    "monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday"
  ), weekday)))
  tables <- list(
    agency = read("agency", c("agency_id", "agency_name", "agency_url", "agency_timezone")),
    stops = stops, routes = routes, trips = trips, stop_times = times,
    calendar = data.frame(service_id = "day", all_days, start_date = day, end_date = day)
  )
  new <- tempfile("londonR-gtfs-")
  dir.create(new)
  on.exit(unlink(new, recursive = TRUE), add = TRUE)
  files <- file.path(new, paste0(names(tables), ".txt"))
  for (i in seq_along(tables)) data.table::fwrite(tables[[i]], files[i])
  zip::zip(out, files, mode = "cherry-pick")
  nrow(trips)
}

# Downloads the street map and timetables, once for each folder.
prepare_network <- function(folder, date) {
  done <- file.path(folder, "date.txt")
  if (file.exists(done)) {
    if (readLines(done) != format(date)) {
      stop("This folder is for ", readLines(done), ". Use that date or a new folder.")
    }
  } else {
    dir.create(folder, recursive = TRUE, showWarnings = FALSE)
    old <- options(timeout = 1800)
    on.exit(options(old))
    get <- function(url, file = tempfile()) {
      utils::download.file(url, file, mode = "wb")
      file
    }
    get(
      "https://download.geofabrik.de/europe/united-kingdom/england/greater-london-latest.osm.pbf",
      file.path(folder, "london.osm.pbf")
    )
    box <- c(xmin = -0.62, ymin = 51.22, xmax = 0.45, ymax = 51.76)
    # Buses, Tube, DLR and trams, then National Rail, Overground and Elizabeth line.
    local <- get("https://data.bus-data.dft.gov.uk/timetable/download/gtfs-file/london/")
    rail <- get("https://github.com/planarnetwork/gb-transit/releases/latest/download/gtfs-national-rail-only.zip")
    trips <- c(
      trim_gtfs(local, file.path(folder, "local.zip"), date, box),
      trim_gtfs(rail, file.path(folder, "rail.zip"), date, box)
    )
    unlink(c(local, rail))
    message("Trips on ", date, ": ", trips[1], " by bus, Tube, DLR and tram, ", trips[2], " by train")
    if (any(trips == 0)) stop("No timetable for ", date, ". Choose another date and a new folder.")
    writeLines(format(date), done)
  }
  r5r::build_network(folder, verbose = FALSE)
}

# Minutes from every start to every place. Trips that take longer than max_minutes
# are left out.
travel_times <- function(network, from, to, date, time = "08:00", max_minutes = 180) {
  out <- r5r::travel_time_matrix(
    network, from, to, mode = c("WALK", "TRANSIT"),
    departure_datetime = as.POSIXct(paste(date, time), tz = "Europe/London"),
    time_window = 60, percentiles = 50, max_trip_duration = max_minutes,
    walk_speed = 4.8, progress = FALSE
  )
  out <- as.data.frame(out)
  names(out) <- c("from", "to", "minutes")
  out[!is.na(out$minutes), ]
}

# 3. Run ----------------------------------------------------------------------

if (!nzchar(Sys.which("java")) || !nzchar(Sys.getenv("JAVA_HOME"))) rJavaEnv::use_java(21)
network <- prepare_network(folder, date)
times <- travel_times(network, from, to, date, time)
head(times)

# Quickest place for each start:
quickest <- times[order(times$minutes), ]
quickest <- quickest[!duplicated(quickest$from), ]
head(quickest)

# write.csv(times, "travel-times.csv", row.names = FALSE)
