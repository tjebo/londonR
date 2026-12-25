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
#' @param year 2025, 2019 or 2015.
#' @param domains Also return the domains the index is made of?
#' @inheritParams london_boundaries
#' @return A data frame with one row per LSOA: its code (`lsoa21cd` or
#'   `lsoa11cd`), `imd_score`, `imd_rank` and `imd_decile`. With `domains = TRUE`,
#'   the same three columns for `income`, `employment`, `education`, `health`,
#'   `crime`, `housing` (barriers to housing and services), `environment` (living
#'   environment), `child_income` (children in income-deprived families, IDACI) and
#'   `older_income` (income deprivation among older people, IDAOPI), such as
#'   `health_decile`. Domain scores have different units, so compare domains by
#'   rank or decile.
#' @source Ministry of Housing, Communities and Local Government, English
#'   indices of deprivation, Open Government Licence v3.0.
#' @export
#' @examplesIf interactive()
#' london_imd(2025)
#'
#' library(ggplot2)
#' ggplot(london_imd(domains = TRUE), aes(area_code = lsoa21cd, value = health_decile)) +
#'   geom_london(linewidth = 0)
london_imd <- function(year = 2025, domains = FALSE, refresh = FALSE) {
  src <- pick_year(imd_sources(), year, "IMD")
  out <- cached(paste0("imd-domains-", src$year), function() {
    file <- download(src$url, ".csv")
    on.exit(unlink(file))
    build_imd(utils::read.csv(file, check.names = FALSE, fileEncoding = "UTF-8-BOM"), src)
  }, refresh)
  if (domains) out else out[1:4]
}

build_imd <- function(raw, src) {
  find <- function(pattern) {
    hit <- grep(pattern, names(raw), value = TRUE)
    if (length(hit) != 1) {
      cli::cli_abort("The deprivation file has changed: no single column for {.val {pattern}}.")
    }
    raw[[hit]]
  }
  number <- function(x) as.numeric(gsub(",", "", x))
  out <- data.frame(code = find("^LSOA code"))
  for (domain in names(imd_domains)) {
    start <- paste0("^", imd_domains[[domain]], " ")
    out[[paste0(domain, "_score")]] <- number(find(paste0(start, "Score")))
    out[[paste0(domain, "_rank")]] <- as.integer(number(find(paste0(start, "Rank"))))
    out[[paste0(domain, "_decile")]] <- as.integer(number(find(paste0(start, "Decile"))))
  }
  names(out)[1] <- src$code
  out <- out[startsWith(find("^Local Authority District code"), "E09"), ]
  rownames(out) <- NULL
  check_rows(out, src)
}

# How each domain is called in the official files.
imd_domains <- c(
  imd = "Index of Multiple Deprivation \\(IMD\\)",
  income = "Income",
  employment = "Employment",
  education = "Education, Skills and Training",
  health = "Health Deprivation and Disability",
  crime = "Crime",
  housing = "Barriers to Housing and Services",
  environment = "Living Environment",
  child_income = "Income Deprivation Affecting Children Index \\(IDACI\\)",
  older_income = "Income Deprivation Affecting Older People \\(IDAOPI\\)"
)
