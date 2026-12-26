#' Downloaded files
#'
#' Boundaries, census tables and map tiles are downloaded once and kept in
#' `london_cache_dir()`, the standard folder R has for this. Nothing is saved until
#' you use a function that needs a download, and nothing is saved anywhere else.
#' Set `options(londonR.cache_dir = "...")` to move the folder.
#'
#' Files that a new version of londonR no longer uses, and map tiles older than half
#' a year, are deleted automatically. `london_cache_clear()` deletes all files
#' londonR saved there.
#'
#' @return `london_cache_dir()` returns a path; `london_cache_clear()` returns
#'   the deleted files, invisibly.
#' @export
#' @examples
#' london_cache_dir()
london_cache_dir <- function() {
  getOption("londonR.cache_dir", tools::R_user_dir("londonR", "cache"))
}

#' @rdname london_cache_dir
#' @export
london_cache_clear <- function() {
  # Only names londonR writes: the option may point at a shared folder.
  files <- list.files(
    london_cache_dir(), pattern = "^londonR-.*\\.rds$", full.names = TRUE
  )
  unlink(files)
  unlink(tile_dir(), recursive = TRUE)
  cli::cli_inform("Deleted {length(files)} cached dataset{?s}.")
  invisible(files)
}

tile_dir <- function() file.path(london_cache_dir(), "londonR-tiles")

cached <- function(key, build, refresh = FALSE) {
  path <- file.path(london_cache_dir(), paste0("londonR-", key, ".rds"))
  if (!refresh && file.exists(path)) return(readRDS(path))
  out <- build()
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  # Written under another name first, so an interrupted save is never reused.
  tmp <- tempfile("londonR-tmp-", dirname(path))
  on.exit(unlink(tmp))
  saveRDS(out, tmp, compress = "xz")
  file.rename(tmp, path)
  remove_outdated(keep = basename(path))
  out
}

# Deletes datasets this version does not use, such as boundaries of an older year.
# Only names londonR writes: the option may point at a shared folder.
remove_outdated <- function(keep = character()) {
  used <- c(boundary_key(boundary_sources()), census_key(census_tables))
  files <- list.files(london_cache_dir(), pattern = "^londonR-.*\\.rds$")
  old <- setdiff(files, c(paste0("londonR-", used, ".rds"), keep))
  unlink(file.path(london_cache_dir(), old))
}

remove_old_tiles <- function(days = 180) {
  tiles <- list.files(tile_dir(), recursive = TRUE, full.names = TRUE)
  age <- difftime(Sys.time(), file.mtime(tiles), units = "days")
  unlink(tiles[!is.na(age) & age > days])
}

download <- function(url, fileext, call = rlang::caller_env()) {
  path <- tempfile("londonR-", fileext = fileext)
  cli::cli_inform("Downloading {.url {url}}")
  tryCatch(
    httr2::request(url) |>
      httr2::req_timeout(300) |>
      httr2::req_retry(max_tries = 4) |>
      httr2::req_perform(path = path),
    error = function(e) {
      cli::cli_abort("Could not download {.url {url}}.", parent = e, call = call)
    }
  )
  path
}
