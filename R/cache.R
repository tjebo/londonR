#' Downloaded files
#'
#' Boundaries, deprivation data and map tiles are downloaded once and kept in
#' `london_cache_dir()`. Set `options(londonR.cache_dir = "...")` to move it.
#' `london_cache_clear()` deletes the files londonR saved there.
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
  saveRDS(out, tmp)
  file.rename(tmp, path)
  out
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
