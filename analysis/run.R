# Run the whole analysis, from raw data to the manuscript draft.
# Run from the project root: source("analysis/run.R")

devtools::load_all()

# 1. Download the raw data into data-raw/
download_data(
  url = "https://insileco-workshop.s3.ca-central-1.amazonaws.com/ai-r-workshop/round_goby_occurrences.csv",
  path = "data-raw/occurrences.csv"
)


# 2. Clean the occurrences
occurrences <- readr::read_csv(
  "data-raw/occurrences.csv",
  col_types = readr::cols(
    .default = readr::col_character(),
    decimalLatitude = readr::col_double(),
    decimalLongitude = readr::col_double()
  )
)

occurrences_clean <- clean_occurrences(
  occurrences,
  exclude_status = c("failed", "extirpated", "eradicated")
)


# 3. Analyse
# Count the records each year, by status and record type, and save the table
records <- summarise_records(occurrences_clean)
readr::write_csv(records, "outputs/records.csv")

# How many watersheds the round goby had reached by the end of each year
spread <- summarise_spread(occurrences_clean)
readr::write_csv(spread, "outputs/spread.csv")

# Fit the logistic curve (slow start, fast spread, ceiling) to that count
parameters <- fit_spread(spread)
readr::write_csv(parameters, "outputs/parameters.csv")


# 4. Plot, and save the figure to outputs/


# 5. Render the manuscript draft
