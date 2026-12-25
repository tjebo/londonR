#' @keywords internal
#' @importFrom rlang .data
#' @importFrom sf st_as_sf
"_PACKAGE"

# st_as_sf is imported so that sf is loaded with londonR. Without it, filtering an
# included dataset such as london_hospitals would break its map points.
