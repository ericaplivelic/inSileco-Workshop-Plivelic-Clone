#' Clean the occurrence records
#'
#' Applies the cleaning rules in order, and reports how many records each
#' rule removes:
#'
#' 1. `date` becomes a Date. Partial dates are kept and set to the first day
#'    of the month (`2004-7`) or of the year (`2004`). `year` comes from the
#'    date, and `month` too when the date gives one; otherwise `month` is
#'    missing, not January.
#' 2. Province codes are written in full: `ON` and `ONT` become Ontario, `QC`
#'    becomes Quebec.
#' 3. Records whose status is in `exclude_status` are removed. Records with no
#'    status are kept, and their status stays missing.
#' 4. Records with the same coordinates and date are duplicates: only the
#'    first is kept.
#'
#' No record is removed for where it is.
#'
#' @param occurrences The records as read, every column as text except
#'   `decimalLatitude` and `decimalLongitude`, which are numbers.
#' @param exclude_status The statuses to remove.
#' @return One row per record kept, with the columns `key`, `date`, `year`,
#'   `month`, `state`, `status`, `record_type`, `hybas_id`, `latitude`, and
#'   `longitude`. `date` is of class Date; `year` and `month` are whole
#'   numbers.
#' @export
clean_occurrences <- function(occurrences, exclude_status) {
  report <- function(rule, before, after) {
    message("clean_occurrences(): ", rule, " removed ", before - after,
            " record(s)")
  }

  # 1. Date
  n <- nrow(occurrences)
  out <- occurrences |>
    tidyr::separate_wider_delim(
      date,
      delim = "-",
      names = c("year", "month", "day"),
      too_few = "align_start",
      cols_remove = FALSE
    ) |>
    dplyr::mutate(
      dplyr::across(c(year, month, day), as.integer),
      date = readr::parse_date(
        paste(year, dplyr::coalesce(month, 1L), dplyr::coalesce(day, 1L),
              sep = "-"),
        format = "%Y-%m-%d"
      )
    )
  report("date", n, nrow(out))

  # 2. Province codes
  n <- nrow(out)
  out <- out |>
    dplyr::mutate(
      state = dplyr::case_when(
        state %in% c("ON", "ONT") ~ "Ontario",
        state == "QC" ~ "Quebec",
        .default = state
      )
    )
  report("province codes", n, nrow(out))

  # 3. Status: %in% is FALSE for a missing status, so those records are kept
  n <- nrow(out)
  out <- out |>
    dplyr::filter(!status %in% exclude_status)
  report("status in exclude_status", n, nrow(out))

  # 4. Duplicates: same coordinates and date, keep the first
  n <- nrow(out)
  out <- out |>
    dplyr::distinct(decimalLatitude, decimalLongitude, date, .keep_all = TRUE)
  report("duplicates", n, nrow(out))

  out |>
    dplyr::select(
      key, date, year, month, state, status,
      record_type = recordType, hybas_id,
      latitude = decimalLatitude, longitude = decimalLongitude
    )
}
