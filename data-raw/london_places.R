# Rebuilds london_stations, london_hospitals and london_gps.
# Run from the package root: Rscript data-raw/london_places.R
# The hospital file changes every year: find the newest "Site data" csv at
# https://digital.nhs.uk/data-and-information/publications/statistical/estates-returns-information-collection
devtools::load_all(quiet = TRUE)

eric <- "https://files.digital.nhs.uk/75/EEA227/ERIC%20-%202025_26%20-%20Site%20data%20-%20v3.csv"
gp <- "https://www.odsdatasearchandexport.nhs.uk/api/getReport?report=epraccur"
naptan <- "https://naptan.api.dft.gov.uk/v1/access-nodes?dataFormat=csv&atcoAreaCodes=910"
tfl <- "https://api.tfl.gov.uk/StopPoint/Mode/"

boroughs <- london_boundaries("borough")

nice_name <- function(x) {
  x <- tools::toTitleCase(tolower(trimws(x)))
  for (w in c("NHS", "GP", "PMS", "UCL", "HIV", "CAMHS")) {
    x <- gsub(paste0("\\b", w, "\\b"), w, x, ignore.case = TRUE)
  }
  x
}

# Points from postcodes, London only, with the borough and LSOA.
place <- function(x) {
  row <- match(clean_postcode(x$postcode), london_postcodes$postcode)
  x <- x[!is.na(row), ]
  p <- london_postcodes[row[!is.na(row)], ]
  x$postcode <- p$postcode
  x[c("lad26cd", "lsoa21cd", "long", "lat")] <- p[c("lad26cd", "lsoa21cd", "long", "lat")]
  x <- sf::st_as_sf(x, coords = c("long", "lat"), crs = 4326)
  x <- x[order(x$name), ]
  rownames(x) <- NULL
  x
}

# Hospitals ------------------------------------------------------------------
raw <- utils::read.csv(download(eric, ".csv"), skip = 1, check.names = FALSE,
                       fileEncoding = "latin1", colClasses = "character")
types <- c(
  "General acute hospital" = "acute",
  "Specialist hospital (acute only)" = "specialist",
  "Mixed service hospital" = "mixed",
  "Community hospital (with inpatient beds)" = "community",
  "Mental Health (including Specialist services)" = "mental health",
  "Mental Health and Learning Disabilities" = "mental health",
  "Learning Disabilities" = "learning disabilities",
  "Other inpatient" = "other inpatient"
)
raw <- raw[raw[["Site Type"]] %in% names(types), ]
london_hospitals <- place(data.frame(
  code = raw[["Site Code"]], name = nice_name(raw[["Site Name"]]),
  trust = nice_name(raw[["Trust Name"]]), type = unname(types[raw[["Site Type"]]]),
  postcode = raw[["Post Code"]]
))

# GP practices ---------------------------------------------------------------
raw <- utils::read.csv(download(gp, ".csv"), header = FALSE, colClasses = "character",
                       fileEncoding = "latin1")
raw <- raw[raw$V13 == "ACTIVE" & raw$V26 == "RO76", ]
london_gps <- place(data.frame(code = raw$V1, name = nice_name(raw$V2), postcode = raw$V10))

# Stations -------------------------------------------------------------------
modes <- c("tube", "dlr", "overground", "elizabeth-line", "tram")
stops <- do.call(rbind, lapply(modes, function(m) {
  d <- jsonlite::fromJSON(download(paste0(tfl, m), ".json"), simplifyVector = FALSE)$stopPoints
  d <- Filter(function(s) s$stopType %in% c("NaptanMetroStation", "NaptanRailStation"), d)
  do.call(rbind, lapply(d, function(s) {
    lines <- unlist(lapply(s$lineModeGroups, function(g) {
      if (g$modeName == m) unlist(g$lineIdentifier)
    }))
    data.frame(
      code = s$naptanId, name = s$commonName, mode = m,
      lines = paste(sort(lines), collapse = ", "),
      rail = "national-rail" %in% unlist(s$modes), long = s$lon, lat = s$lat
    )
  }))
}))
join <- function(x) paste(unique(x[nzchar(x)]), collapse = ", ")
tfl_stations <- do.call(rbind, lapply(split(stops, stops$code), function(s) {
  data.frame(
    code = s$code[1], name = s$name[1],
    modes = join(c(s$mode, if (any(s$rail)) "national-rail")), lines = join(s$lines),
    long = s$long[1], lat = s$lat[1]
  )
}))
rail <- utils::read.csv(download(naptan, ".csv"), colClasses = "character")
rail <- rail[rail$StopType == "RLY" & rail$Status == "active", ]
rail <- data.frame(
  code = sub("^9100", "910G", rail$ATCOCode), name = rail$CommonName,
  modes = "national-rail", lines = "",
  long = as.numeric(rail$Longitude), lat = as.numeric(rail$Latitude)
)
all <- rbind(tfl_stations, rail[!rail$code %in% tfl_stations$code & !is.na(rail$long), ])
all$name <- trimws(gsub(
  "( Underground| DLR| Rail| \\(London\\))* (Station|Tram Stop)$|\\(London\\)", "", all$name
))
all <- sf::st_as_sf(all, coords = c("long", "lat"), crs = 4326)
hit <- sf::st_intersects(sf::st_transform(all, 27700), boroughs)
all$lad26cd <- vapply(hit, function(i) if (length(i)) boroughs$lad26cd[i[1]] else NA_character_, "")
london_stations <- all[!is.na(all$lad26cd), c("code", "name", "modes", "lines", "lad26cd")]
london_stations <- london_stations[order(london_stations$name), ]
rownames(london_stations) <- NULL

stopifnot(
  nrow(london_hospitals) > 80, nrow(london_gps) > 1000, nrow(london_stations) > 500,
  !anyDuplicated(london_stations$code), !anyDuplicated(london_gps$code)
)
for (d in c("london_hospitals", "london_gps", "london_stations")) {
  x <- get(d)
  attr(x, "retrieved") <- Sys.Date()
  assign(d, x)
  save(list = d, file = file.path("data", paste0(d, ".rda")), compress = "xz", version = 3)
}
