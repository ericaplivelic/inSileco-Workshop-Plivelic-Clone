#' Fit a logistic curve to the number of watersheds reached
#'
#' The spread of an invader often follows an S-shaped curve: a slow start, a
#' fast spread, then a ceiling. This fits that curve,
#' `watersheds = asym / (1 + exp((xmid - year) / scal))`,
#' to the yearly count by nonlinear least squares.
#'
#' The three parameters, in plain words:
#' - `asym`, the ceiling: the number of watersheds the count levels off at.
#' - `xmid`, the year the spread was fastest.
#' - `scal`, the pace of the rise, in years: the smaller, the faster.
#'
#' @param spread The yearly count of watersheds, as returned by
#'   [summarise_spread()].
#' @return A table with one row per parameter (`asym`, `xmid`, `scal`) and
#'   three columns: `parameter`, `estimate`, and `std_error`, its standard
#'   error.
#' @export
fit_spread <- function(spread) {
  # SSlogis() is exactly the curve above, with the parameters in the order
  # asym, xmid, scal. It finds its own starting values for the fit, so none
  # are typed in here.
  fit <- stats::nls(
    watersheds ~ stats::SSlogis(year, asym, xmid, scal),
    data = spread
  )

  # Turn the fit's table of coefficients into a tidy table
  coefs <- summary(fit)$coefficients
  dplyr::tibble(
    parameter = rownames(coefs),
    estimate = coefs[, "Estimate"],
    std_error = coefs[, "Std. Error"]
  )
}
