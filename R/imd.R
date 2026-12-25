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
#' @inheritParams london_boundaries
#' @return A data frame with one row per LSOA: its code (`lsoa21cd` or
#'   `lsoa11cd`), `imd_score`, `imd_rank` and `imd_decile`.
#' @source Ministry of Housing, Communities and Local Government, English
#'   indices of deprivation, Open Government Licence v3.0.
#' @export
#' @examplesIf interactive()
#' london_imd(2025)
london_imd <- function(year = 2025, refresh = FALSE) {
  src <- pick_year(imd_sources(), year, "IMD")
  cached(paste0("imd-", src$year), function() {
    file <- download(src$url, ".csv")
    on.exit(unlink(file))
    build_imd(utils::read.csv(file, check.names = FALSE, fileEncoding = "UTF-8-BOM"), src)
  }, refresh)
}

build_imd <- function(raw, src) {
  find <- function(pattern) {
    hit <- grep(pattern, names(raw), value = TRUE)
    if (length(hit) != 1) {
      cli::cli_abort("The deprivation file has changed: no single column for {.val {pattern}}.")
    }
    raw[[hit]]
  }
  imd <- "^Index of Multiple Deprivation \\(IMD\\) "
  number <- function(x) as.numeric(gsub(",", "", x))
  out <- data.frame(
    code = find("^LSOA code"),
    imd_score = number(find(paste0(imd, "Score"))),
    imd_rank = as.integer(number(find(paste0(imd, "Rank")))),
    imd_decile = as.integer(number(find(paste0(imd, "Decile"))))
  )
  names(out)[1] <- src$code
  out <- out[startsWith(find("^Local Authority District code"), "E09"), ]
  rownames(out) <- NULL
  check_rows(out, src)
}
