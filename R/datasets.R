datastore <- "https://data.london.gov.uk/download/20od9"
ons <- "https://services1.arcgis.com/ESMARspQHYMw9BZ9/arcgis/rest/services"
govuk <- "https://assets.publishing.service.gov.uk/media"

ons_url <- function(service, code) {
  paste0(
    ons, "/", service, "/FeatureServer/0/query?where=",
    utils::URLencode(paste0(code, " LIKE 'E09%'"), reserved = TRUE),
    "&outFields=*&outSR=4326&f=geojson"
  )
}

# n is the number of London areas, checked after every download.
boundary_sources <- function() {
  zip11 <- paste0(datastore, "/9ba8c833-6370-4b11-abdc-314aa020d5e0/statistical-gis-boundaries-london.zip")
  data.frame(
    geography = c("borough", "ward", "ward", "lsoa", "lsoa", "msoa", "msoa"),
    year = c(2026, 2026, 2011, 2021, 2011, 2021, 2011),
    code = c("lad26cd", "wd26cd", "wd11cd", "lsoa21cd", "lsoa11cd", "msoa21cd", "msoa11cd"),
    from_code = c("LAD26CD", "WD26CD", "GSS_CODE", "lsoa21cd", "LSOA11CD", "msoa21cd", "MSOA11CD"),
    from_name = c("LAD26NM", "WD26NM", "NAME", "lsoa21nm", "LSOA11NM", "msoa21nm", "MSOA11NM"),
    n = c(33, 704, 649, 4994, 4835, 1002, 983),
    file = c(NA, NA, "London_Ward.shp", NA, "LSOA_2011_London_gen_MHW.shp", NA, "MSOA_2011_London_gen_MHW.shp"),
    url = c(
      ons_url("Local_Authority_Districts_May_2026_Boundaries_UK_BGC", "LAD26CD"),
      ons_url("WD_MAY_2026_UK_BGC", "LAD26CD"),
      zip11,
      paste0(datastore, "/2a5e50ac-c22e-4d68-89e2-85f1e0ff9057/LB_LSOA2021_shp.zip"),
      zip11,
      paste0(datastore, "/f6d9340a-2ccb-46ad-846b-c9122b4b5d1f/LB_MSOA2021_shp.zip"),
      zip11
    )
  )
}

imd_sources <- function() {
  data.frame(
    year = c(2025, 2019, 2015),
    code = c("lsoa21cd", "lsoa11cd", "lsoa11cd"),
    n = c(4994, 4835, 4835),
    url = paste0(govuk, c(
      "/691ded56d140bbbaa59a2a7d/File_7_IoD2025_All_Ranks_Scores_Deciles_Population_Denominators.csv",
      "/5dc407b440f0b6379a7acc8d/File_7_-_All_IoD2019_Scores__Ranks__Deciles_and_Population_Denominators_3.csv",
      "/5a7ffd55ed915d74e33f7ca4/File_7_ID_2015_All_ranks__deciles_and_scores_for_the_Indices_of_Deprivation__and_population_denominators.csv"
    ))
  )
}

#' Datasets londonR knows about
#'
#' Every dataset has a help page with its columns, source and limits. Open it with
#' the name in `get_with`, such as `?london_gps` or `?london_imd_2025`.
#'
#' @return A data frame with the function that returns each dataset, its year,
#'   code column, licence and source.
#' @export
#' @examples
#' london_datasets()[, c("dataset", "year", "get_with")]
london_datasets <- function() {
  b <- boundary_sources()
  i <- imd_sources()
  row <- function(dataset, year, code, get_with, source) {
    data.frame(dataset, year, code, get_with, licence = "Open Government Licence", source)
  }
  rbind(
    row("postcodes", NA, "postcode", "london_postcodes", "https://geoportal.statistics.gov.uk"),
    row(paste(b$geography, "boundaries"), b$year, b$code,
        sprintf("london_boundaries(\"%s\", year = %d)", b$geography, as.integer(b$year)), b$url),
    row("Index of Multiple Deprivation", i$year, i$code,
        c("london_imd_2025", "london_imd_2019", "london_imd_2015"), i$url),
    row(paste("census:", census_tables$topic), 2021, "lsoa21cd",
        sprintf("london_census(\"%s\")", census_tables$topic),
        paste0("https://www.nomisweb.co.uk/datasets/c2021", tolower(census_tables$table))),
    row("stations", 2026, "lad26cd", "london_stations", "https://api.tfl.gov.uk"),
    row("NHS hospitals", 2026, "lsoa21cd", "london_hospitals", "https://digital.nhs.uk"),
    row("GP practices", 2026, "lsoa21cd", "london_gps", "https://www.odsdatasearchandexport.nhs.uk"),
    row("bus stops", 2026, "lad26cd", "london_bus_stops", "https://naptan.api.dft.gov.uk"),
    row("air quality", 2022, "lsoa21cd", "london_air_quality", "https://data.london.gov.uk/dataset/2lg5g"),
    row("public transport access", 2015, "lsoa11cd", "london_transport_access", "https://data.london.gov.uk/dataset/24rz6"),
    row("travel times to hospitals and GPs", 2019, "lsoa11cd", "london_travel_times",
        "https://www.gov.uk/government/statistical-data-sets/journey-time-statistics-data-tables-jts"),
    row("public transport times to hospitals", 2027, "lsoa21cd", "london_hospital_times",
        "https://github.com/tjebo/londonR/blob/main/data-raw/london_hospital_times.R"),
    row("public transport times to GPs", 2027, "lsoa21cd", "london_gp_times",
        "https://github.com/tjebo/londonR/blob/main/data-raw/london_hospital_times.R"),
    row("crime", 2026, "lsoa21cd", "london_crime", "https://data.police.uk"),
    row("homicides", 2025, "lad26cd", "london_homicides", "https://data.london.gov.uk/dataset/2l1w8"),
    row("weather", 2026, NA, "london_weather", "https://www.metoffice.gov.uk/research/climate/maps-and-data/historic-station-data")
  )
}
