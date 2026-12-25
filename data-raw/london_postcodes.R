# Rebuilds data/london_postcodes.rda from the ONS Postcode Directory (ONSPD).
# Run from the package root: Rscript data-raw/london_postcodes.R
# Needs only httr2 and jsonlite, and takes a few minutes.
#
# ONS renames columns when geographies change (WD26CD becomes WD27CD, for
# example). If a query fails, check the column names below first.

ons <- "https://services1.arcgis.com/ESMARspQHYMw9BZ9/arcgis/rest/services"
onspd <- "ONSPD_Online_latest_Postcode_Centroids"
oa_ward11 <- "OA11_WD11_LAD11_EW_LU_c4b4fca58da744d49f0300d9fba8afc2"
region <- "RGN26CD = 'E12000007'"

# The service sometimes answers a valid page with an error, so every page is
# checked and failed ones are asked for again. The build stops if any row is
# missing at the end. Requests also stall at random, so early rounds give up on
# them quickly.
fetch_all <- function(service, where, fields, order_by, page = 2000, rounds = 10) {
  query <- function(..., timeout = 90) {
    httr2::request(paste0(ons, "/", service, "/FeatureServer/0/query")) |>
      httr2::req_url_query(where = where, f = "json", ...) |>
      httr2::req_timeout(timeout)
  }
  count <- httr2::req_perform(query(returnCountOnly = "true")) |>
    httr2::resp_body_json(check_type = FALSE)
  total <- count$count
  stopifnot(is.numeric(total), total > 0)

  offsets <- seq(0, total - 1, by = page)
  pages <- vector("list", length(offsets))
  for (round in seq_len(rounds)) {
    todo <- which(vapply(pages, is.null, NA))
    if (!length(todo)) break
    message(service, ": round ", round, ", ", length(todo), " pages to fetch")
    if (round > 1) Sys.sleep(3)
    reqs <- lapply(offsets[todo], function(o) {
      query(
        outFields = paste(fields, collapse = ","), returnGeometry = "false",
        orderByFields = order_by, resultRecordCount = page,
        resultOffset = format(o, scientific = FALSE),
        timeout = if (round <= 5) 15 else 90
      )
    })
    resps <- httr2::req_perform_parallel(
      reqs, on_error = "continue", max_active = 6, progress = FALSE
    )
    for (i in seq_along(todo)) {
      if (!inherits(resps[[i]], "httr2_response")) next
      body <- tryCatch(
        jsonlite::fromJSON(httr2::resp_body_string(resps[[i]])),
        error = function(e) NULL
      )
      if (is.data.frame(body$features)) {
        pages[[todo[i]]] <- body$features$attributes[fields]
      }
    }
  }
  out <- do.call(rbind, pages)
  if (is.null(out) || nrow(out) != total) {
    stop(service, ": expected ", total, " rows, got ", NROW(out))
  }
  out
}

# Some City of London output areas span several 2011 wards, or have no ward marked
# SMPOPIND = 0 (the ONS best fit). Use the best fit, else the largest share.
wards <- fetch_all(
  oa_ward11, "LAD11CD LIKE 'E09%'", c("OA11CD", "WD11CD", "SMPOPIND", "PERCENTAGE_BF"),
  order_by = "ObjectId"
)
wards <- wards[order(wards$SMPOPIND, -wards$PERCENTAGE_BF), ]
wards <- wards[!duplicated(wards$OA11CD), ]

raw <- fetch_all(
  onspd, region,
  c("PCDS", "DOTERM", "OA11CD", "LSOA11CD", "MSOA11CD", "OA21CD", "LSOA21CD",
    "MSOA21CD", "WD26CD", "LAD26CD", "LAT", "LONG"),
  order_by = "OBJECTID"
)
stopifnot(!anyDuplicated(raw$PCDS), !anyDuplicated(wards$OA11CD))

terminated <- as.character(raw$DOTERM)
terminated[!is.na(terminated) & !nzchar(trimws(terminated))] <- NA

london_postcodes <- data.frame(
  postcode = raw$PCDS,
  active = is.na(terminated),
  terminated = as.Date(
    ifelse(is.na(terminated), NA, paste0(terminated, "01")), format = "%Y%m%d"
  ),
  lad26cd = raw$LAD26CD,
  wd26cd = raw$WD26CD,
  wd11cd = wards$WD11CD[match(raw$OA11CD, wards$OA11CD)],
  msoa21cd = raw$MSOA21CD,
  lsoa21cd = raw$LSOA21CD,
  oa21cd = raw$OA21CD,
  msoa11cd = raw$MSOA11CD,
  lsoa11cd = raw$LSOA11CD,
  lat = raw$LAT,
  long = raw$LONG
)
london_postcodes <- london_postcodes[order(london_postcodes$postcode), ]
rownames(london_postcodes) <- NULL
stopifnot(sum(is.na(london_postcodes$terminated)) == sum(london_postcodes$active))

attr(london_postcodes, "source") <- "ONS Postcode Directory (latest online release)"
attr(london_postcodes, "retrieved") <- Sys.Date()

save(london_postcodes, file = "data/london_postcodes.rda", compress = "xz", version = 3)
print(summary(london_postcodes))
print(colSums(is.na(london_postcodes)))
message(nrow(london_postcodes), " postcodes, ",
        round(file.size("data/london_postcodes.rda") / 1e6, 2), " MB")
