#' Index of Multiple Deprivation for London
#'
#' The Index of Multiple Deprivation (IMD) combines measures of income, employment,
#' education, health, crime, housing and living environment for each Lower layer
#' Super Output Area (LSOA), a small census area, see [london_areas].
#'
#' Rank 1 and decile 1 are the most deprived. Ranks and deciles compare each
#' area with all of England, not only London. The 2025 index uses 2021 LSOAs;
#' 2019 and 2015 use 2011 LSOAs, and the code column is named to match.
#'
#' All three years come with the package, so this works offline.
#'
#' @param year 2025, 2019 or 2015.
#' @param domains Also return the domains the index is made of?
#' @return A data frame with one row per LSOA: its code (`lsoa21cd` or
#'   `lsoa11cd`), `imd_score`, `imd_rank` and `imd_decile`. With `domains = TRUE`,
#'   the same three columns for `income`, `employment`, `education`, `health`,
#'   `crime`, `housing` (barriers to housing and services), `environment` (living
#'   environment), `child_income` (children in income-deprived families, IDACI) and
#'   `older_income` (income deprivation among older people, IDAOPI), such as
#'   `health_decile`. Domain scores have different units, so compare domains by
#'   rank or decile.
#' @source Ministry of Housing, Communities and Local Government, English indices
#'   of deprivation [2025](https://www.gov.uk/government/statistics/english-indices-of-deprivation-2025),
#'   [2019](https://www.gov.uk/government/statistics/english-indices-of-deprivation-2019) and
#'   [2015](https://www.gov.uk/government/statistics/english-indices-of-deprivation-2015),
#'   [Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
#' @export
#' @examplesIf interactive()
#' london_imd(2025)
#'
#' library(ggplot2)
#' ggplot(london_imd(domains = TRUE), aes(area_code = lsoa21cd, value = health_decile)) +
#'   geom_london(linewidth = 0)
london_imd <- function(year = 2025, domains = FALSE) {
  src <- pick_year(imd_sources(), year, "IMD")
  out <- imd_data[[as.character(src$year)]] # in R/sysdata.rda
  if (domains) out else out[1:4]
}
