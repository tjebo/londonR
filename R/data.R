#' London postcodes, active and terminated
#'
#' Every postcode in the London region, with the areas it belongs to. Column
#' names carry the year of the geography (`lsoa11cd` is a 2011 LSOA, `lsoa21cd`
#' a 2021 one), and the boundaries from [london_boundaries()] use the same
#' names, so different years cannot be joined by accident.
#'
#' @format A data frame with one row per postcode:
#' \describe{
#'   \item{postcode}{Postcode, such as `"SW1A 1AA"`.}
#'   \item{active}{`TRUE` if in use, `FALSE` if terminated.}
#'   \item{terminated}{First day of the month of termination, `NA` if active.}
#'   \item{lad26cd}{Borough code.}
#'   \item{wd26cd, wd11cd}{Ward code, 2026 and 2011. 2011 wards are assigned
#'     through 2011 output areas; a few in the City of London span several wards
#'     and get the best fit. One Bromley postcode was outside London in 2011, so
#'     it has no `wd11cd`, and its other 2011 codes are not in London.}
#'   \item{msoa21cd, lsoa21cd, oa21cd}{2021 census area codes.}
#'   \item{msoa11cd, lsoa11cd}{2011 census area codes.}
#'   \item{lat, long}{Location in degrees (WGS84).}
#' }
#' [london_areas] explains the abbreviations.
#'
#' `attr(london_postcodes, "retrieved")` gives the download date.
#'
#' @source Office for National Statistics, ONS Postcode Directory, under the
#'   Open Government Licence v3.0. Contains OS data (c) Crown copyright and
#'   database right. Contains Royal Mail data (c) Royal Mail copyright and
#'   database right. Contains National Statistics data (c) Crown copyright and
#'   database right.
"london_postcodes"

#' Made-up patients for examples
#'
#' Random active London postcodes with random outcomes. No real people.
#'
#' @format A data frame with columns `id`, `postcode`, `age` and `pcr`
#'   (`TRUE` for the event).
"example_patients"

#' Stations, hospitals and GP practices in London
#'
#' Points for maps, as sf objects in WGS84 (EPSG:4326).
#'
#' `london_stations` has Tube, DLR, London Overground, Elizabeth line, tram and
#' other rail stations. Large interchanges appear once per network: Stratford has
#' separate Tube, DLR and rail entries.
#'
#' `london_hospitals` has NHS trust sites with inpatient services, as the trusts
#' report them for 2025/26. It has no private hospitals or outpatient clinics.
#' Names are as reported. `london_gps` has the main sites of active GP practices,
#' not their branches. Both are placed at the centre of their postcode.
#'
#' @format Columns:
#' \describe{
#'   \item{code}{Official code of the station, site or practice.}
#'   \item{name}{Name.}
#'   \item{modes}{Stations: `"tube"`, `"dlr"`, `"overground"`, `"elizabeth-line"`,
#'     `"tram"`, `"national-rail"`, separated by commas.}
#'   \item{lines}{Stations: Transport for London lines, separated by commas.}
#'   \item{trust}{Hospitals: NHS trust.}
#'   \item{type}{Hospitals: `"acute"`, `"specialist"`, `"community"`, `"mixed"`,
#'     `"mental health"` or `"other inpatient"`.}
#'   \item{postcode}{Hospitals and practices: postcode.}
#'   \item{lad26cd, lsoa21cd}{Borough and LSOA code, see [london_areas]. Stations
#'     have only the borough.}
#' }
#' The attribute `retrieved` gives the download date.
#' @source Stations: Powered by TfL Open Data, and the National Public Transport
#'   Access Nodes (NaPTAN) of the Department for Transport. Hospitals: NHS England,
#'   Estates Returns Information Collection 2025/26. Practices: NHS England,
#'   Organisation Data Service. Contains public sector information licensed under
#'   the Open Government Licence v3.0. Contains OS data (c) Crown copyright and
#'   database rights.
#' @examplesIf interactive()
#' library(ggplot2)
#' acute <- subset(london_hospitals, type == "acute")
#' ggplot() +
#'   basemap_london() +
#'   geom_sf(data = acute, colour = "red") +
#'   geom_sf_text(aes(label = name), data = acute, size = 2, vjust = -1)
#'
#' # Only Tube stations
#' tube <- london_stations[grepl("tube", london_stations$modes), ]
#' @name london_places
NULL

#' @rdname london_places
"london_stations"

#' @rdname london_places
"london_hospitals"

#' @rdname london_places
"london_gps"
