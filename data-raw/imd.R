# Rebuilds london_imd_2025, london_imd_2019 and london_imd_2015.
# Run from the package root after changing imd_sources():
# Rscript data-raw/imd.R
devtools::load_all(quiet = TRUE)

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

src <- imd_sources()
imd_data <- lapply(seq_len(nrow(src)), function(i) {
  raw <- utils::read.csv(download(src$url[i], ".csv"), check.names = FALSE, fileEncoding = "UTF-8-BOM")
  build_imd(raw, src[i, ])
})
names(imd_data) <- src$year
stopifnot(!anyNA(unlist(lapply(imd_data, function(x) x[-1]))))

london_imd_2025 <- imd_data[["2025"]]
london_imd_2019 <- imd_data[["2019"]]
london_imd_2015 <- imd_data[["2015"]]
for (d in c("london_imd_2025", "london_imd_2019", "london_imd_2015")) {
  save(list = d, file = file.path("data", paste0(d, ".rda")), compress = "xz", version = 3)
}
