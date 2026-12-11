#' Count how many records there are each year, by status and record type
#'
#' Groups the cleaned records by year, status, and record type, and counts
#' how many records fall in each group. For example, one row might say:
#' "in 2010, there were 25 established records from the literature".
#'
#' Two things to know when reading the result:
#' - Most records have no status. They are not dropped: they are counted in
#'   their own group, where `status` is shown as missing (`NA`).
#' - Only years that have at least one record appear. A year with no records
#'   (such as 1991) is left out, not listed with a count of zero.
#'
#' @param occurrences The cleaned records, as returned by [clean_occurrences()].
#' @return A table with one row for each year, status, and record type found
#'   in the data, and four columns: `year`, `status`, `record_type`, and
#'   `records` (how many records are in that group). The `records` column
#'   adds up to the number of cleaned records.
#' @export
summarise_records <- function(occurrences) {
  occurrences |>
    # count() makes one row per combination that exists in the data, and
    # keeps a missing status as a group of its own
    dplyr::count(year, status, record_type, name = "records")
}
