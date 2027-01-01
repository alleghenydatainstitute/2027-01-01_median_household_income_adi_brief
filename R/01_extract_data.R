# Allegheny Data Institute
# Median household income brief
# Extract and validate PostgreSQL data

library(DBI)
library(RPostgres)
library(keyring)
library(readr)
library(dplyr)

extract_household_income <- function() {
  # Retrieve local database configuration
  db_host <- Sys.getenv("ADI_DB_HOST")
  db_user <- Sys.getenv("ADI_DB_USER")

  if (!nzchar(db_host) || !nzchar(db_user)) {
    stop("Set ADI_DB_HOST and ADI_DB_USER before connecting.")
  }

  # Connect to the ADI database in read-only mode
  con <- dbConnect(
    Postgres(),
    host = db_host,
    port = 5432,
    dbname = "allegheny_data_institute",
    user = db_user,
    password = key_get(
      service = "adi_postgres",
      username = db_user
    ),
    options = "-c default_transaction_read_only=on"
  )

  # Close the connection when the function exits
  on.exit(dbDisconnect(con), add = TRUE)

  # Confirm read-only connection
  stopifnot(
    dbGetQuery(con, "SHOW transaction_read_only")[[1]] == "on"
  )

  # Retrieve data using our saved SQL script
  sql <- read_file("sql/01_get_household_income.sql")
  income <- dbGetQuery(con, sql)

  # Validate dataset
  expected <- expand.grid(
    period_end = c(2009, 2014, 2019, 2024),
    group_code = c("all", LETTERS[1:9])
  )

  stopifnot(
    nrow(income) == 40L,
    setequal(
      paste(income$period_end, income$group_code),
      paste(expected$period_end, expected$group_code)
    ),
    all(income$validation == "ok"),
    all(income$target_dollar_year == 2024),
    all(income$period_end - income$period_start == 4),
    all(is.finite(income$adjusted_estimate)),
    all(is.finite(income$adjusted_moe90)),
    all(income$adjusted_moe90 >= 0)
  )

  # Export the database extract
  write_csv(
    income,
    "data/raw/household_income_extract.csv"
  )

  message("Successfully extracted and validated 40 observations.")

  return(income)
}

# Execute the extraction
income <- extract_household_income()

# Display coverage summary
income |>
  group_by(period_end) |>
  summarise(
    observations = n(),
    unique_groups = n_distinct(group_code),
    .groups = "drop"
  ) |>
  print()
