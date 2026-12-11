#' Count how many watersheds the round goby had reached by the end of each year
#'
#' For each watershed (`hybas_id`), finds the first year it has a record: that
#' is the year the watershed was reached. Then counts, for every year from the
#' first record to the last, how many watersheds were reached for the first
#' time that year, and how many had been reached so far.
#'
#' Records with no watershed or no year can't be placed in time or space, so
#' they are left out, and their number is reported.
#'
#' @param occurrences The cleaned records, as returned by [clean_occurrences()].
#' @return A table with one row per year, from the first record to the last,
#'   and three columns: `year`; `new_watersheds`, the watersheds reached for
#'   the first time that year (0 when none); and `watersheds`, the watersheds
#'   reached so far.
#' @export
summarise_spread <- function(occurrences) {
  # Leave out records with no watershed or no year, and say how many
  used <- occurrences |>
    dplyr::filter(!is.na(hybas_id), !is.na(year))
  message("summarise_spread(): ", nrow(occurrences) - nrow(used),
          " record(s) with no watershed or no year not used")

  used |>
    # The year each watershed was first reached
    dplyr::summarise(year = min(year), .by = hybas_id) |>
    # How many watersheds were first reached each year
    dplyr::count(year, name = "new_watersheds") |>
    # Add the years with no new watershed, with a count of 0
    tidyr::complete(
      year = seq(min(used$year), max(used$year)),
      fill = list(new_watersheds = 0L)
    ) |>
    # Running total: the watersheds reached so far
    dplyr::mutate(watersheds = cumsum(new_watersheds))
}
