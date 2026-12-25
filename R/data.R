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
