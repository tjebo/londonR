# Rebuilds london_crime and london_homicides. Needs python3 (standard library only).
# Run from the package root: Rscript data-raw/london_crime.R
# To update: set the newest month from https://data.police.uk/data/, and the links
# to the newest files from
# https://data.london.gov.uk/dataset/mps-homicide-dashboard-data-2l1w8 and
# https://www.gov.uk/government/statistical-data-sets/police-recorded-crime-and-outcomes-open-data-tables
devtools::load_all(quiet = TRUE)

month <- "2026-10"
met <- "https://data.london.gov.uk/download/2l1w8/bre/Homicide%20Victims%202003%20-%20Dec%2025.csv"
forces <- paste0("https://assets.publishing.service.gov.uk/media/", c(
  "6ad234c767af5c09d047971d/prc-pfa-mar2013-onwards-tables-221026.ods",
  "680799ed8c1316be7978e6cd/prc-pfa-mar2008-mar2012-tabs.ods",
  "68079a4f3bdfd1243078e6d2/prc-pfa-0203-to-0607-tabs.ods"
))
years <- 2003:2025
python <- function(...) {
  stopifnot(system2("python3", c("data-raw/london_crime.py", ...)) == 0)
}

# Crime ----------------------------------------------------------------------
file <- Sys.getenv("LONDONR_CRIME_CSV") # a finished download, to save time
if (!nzchar(file)) {
  file <- tempfile(fileext = ".csv")
  python("crime", month, file)
}
raw <- utils::read.csv(file)
lsoas <- names(area_names$lsoa21cd)
message(sprintf(
  "%d crimes, %.1f%% without a London LSOA (left out)",
  sum(raw$n), 100 * sum(raw$n[!raw$lsoa %in% lsoas]) / sum(raw$n)
))
raw <- raw[raw$lsoa %in% lsoas, ]
raw$category <- factor(gsub("[ -]", "_", tolower(raw$category)))
counts <- tapply(raw$n, list(factor(raw$lsoa, lsoas), raw$category), sum, default = 0L)
people <- residents("lsoa21cd")
london_crime <- data.frame(
  lsoa21cd = rep(lsoas, ncol(counts)),
  category = factor(rep(colnames(counts), each = length(lsoas))),
  n = as.integer(counts)
)
london_crime$residents <- as.integer(people[london_crime$lsoa21cd])
attr(london_crime, "period") <- range(raw$month)

# Homicides ------------------------------------------------------------------
raw <- utils::read.csv(download(met, ".csv"), fileEncoding = "UTF-8-BOM")
raw$year <- 2000 + as.integer(sub(".*-", "", raw$Recorded.Date))
fix <- function(x) tolower(gsub("&", "and", x))
raw$lad26cd <- names(area_names$lad26cd)[match(fix(raw$Borough), fix(area_names$lad26cd))]
message(sum(is.na(raw$lad26cd)), " homicides without a borough (left out)")

city <- tempfile(fileext = ".csv")
python("city-homicides", city, vapply(forces, download, "", fileext = ".ods"))
city <- utils::read.csv(city)

boroughs <- sort(names(area_names$lad26cd))
london_homicides <- expand.grid(lad26cd = boroughs, year = years, stringsAsFactors = FALSE)
london_homicides$name <- unname(area_names$lad26cd[london_homicides$lad26cd])
n <- table(factor(raw$lad26cd, boroughs), factor(raw$year, years))
london_homicides$n <- as.integer(n)
is_city <- london_homicides$lad26cd == "E09000001"
london_homicides$n[is_city] <- city$n[match(london_homicides$year[is_city], city$year)]
london_homicides$residents <- as.integer(residents("lad26cd")[london_homicides$lad26cd])
london_homicides <- london_homicides[c("lad26cd", "name", "year", "n", "residents")]

stopifnot(
  !anyNA(london_crime), !anyNA(london_homicides),
  length(unique(raw$year)) == length(years), sum(london_crime$n) > 9e5
)
for (d in c("london_crime", "london_homicides")) {
  x <- get(d)
  attr(x, "retrieved") <- Sys.Date()
  assign(d, x)
  save(list = d, file = file.path("data", paste0(d, ".rda")), compress = "xz", version = 3)
}
