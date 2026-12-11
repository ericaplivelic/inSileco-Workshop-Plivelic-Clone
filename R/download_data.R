#' Download the raw data
#'
#' Downloads a file from `url` and saves it, unchanged, to `path`.
#' Creates the folder of `path` when it is missing.
#'
#' @param url URL of the file to download.
#' @param path Where to save the file, relative to the project root.
#' @return `path`, invisibly.
#' @export
download_data <- function(url, path) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  utils::download.file(url, destfile = path, mode = "wb")
  invisible(path)
}
