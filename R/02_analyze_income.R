# Allegheny Data Institute
# Household income and racial income gap analysis

library(dplyr)
library(tidyr)
library(readr)

income <- read_csv(
  "data/raw/household_income_extract.csv",
  show_col_types = FALSE
)

# Prepare estimates and 90% confidence intervals
chart_data <- income |>
  mutate(
    lower90 = adjusted_estimate - adjusted_moe90,
    upper90 = adjusted_estimate + adjusted_moe90
  )

# 1. Changes in real household income: 2009–2024
income_changes <- income |>
  filter(period_end %in% c(2009, 2024)) |>
  select(
    group_code,
    group_label,
    period_end,
    adjusted_estimate,
    adjusted_moe90
  ) |>
  pivot_wider(
    names_from = period_end,
    values_from = c(adjusted_estimate, adjusted_moe90)
  ) |>
  mutate(
    change = adjusted_estimate_2024 -
      adjusted_estimate_2009,
    pct_change = 100 * change / adjusted_estimate_2009,
    change_moe90 = sqrt(
      adjusted_moe90_2009^2 + adjusted_moe90_2024^2
    ),
    significant_90 = abs(change) > change_moe90
  ) |>
  arrange(group_code)

# 2. Establish White-alone household income benchmark
white_income <- income |>
  filter(group_code == "A") |>
  transmute(
    period_end,
    white_estimate = adjusted_estimate,
    white_moe90 = adjusted_moe90
  )

# Compare the six other Census racial groups
racial_gaps <- income |>
  filter(group_code %in% LETTERS[2:7]) |>
  left_join(white_income, by = "period_end") |>
  mutate(
    gap = white_estimate - adjusted_estimate,
    gap_moe90 = sqrt(
      white_moe90^2 + adjusted_moe90^2
    )
  )

# 3. Test changes in racial income gaps
gap_changes <- racial_gaps |>
  filter(period_end %in% c(2009, 2024)) |>
  select(
    group_code,
    group_label,
    period_end,
    gap,
    gap_moe90
  ) |>
  pivot_wider(
    names_from = period_end,
    values_from = c(gap, gap_moe90)
  ) |>
  mutate(
    gap_change = gap_2024 - gap_2009,
    absolute_gap_change = abs(gap_2024) - abs(gap_2009),
    change_moe90 = sqrt(
      gap_moe90_2009^2 + gap_moe90_2024^2
    ),
    z_score = gap_change / (change_moe90 / qnorm(0.95)),
    p_value = 2 * pnorm(-abs(z_score)),
    p_holm = p.adjust(p_value, method = "holm"),
    significant_90 = p_value < 0.10,
    significant_holm_90 = p_holm < 0.10,
    direction = case_when(
      sign(gap_2009) != sign(gap_2024) ~ "Reversed",
      absolute_gap_change > 0 ~ "Widened",
      absolute_gap_change < 0 ~ "Narrowed",
      TRUE ~ "Unchanged"
    )
  )

# 4. Export processed datasets
write_csv(
  chart_data,
  "data/processed/household_income_chart_data.csv"
)

write_csv(
  income_changes,
  "data/processed/household_income_changes.csv"
)

write_csv(
  racial_gaps,
  "data/processed/racial_income_gaps.csv"
)

write_csv(
  gap_changes,
  "data/processed/racial_gap_changes.csv"
)

# 5. Display results
print(
  income_changes |>
    select(group_label, change, pct_change, significant_90),
  n = Inf,
  width = Inf
)

print(
  gap_changes |>
    select(
      group_label,
      gap_2009,
      gap_2024,
      absolute_gap_change,
      direction,
      significant_90,
      significant_holm_90
    ),
  n = Inf,
  width = Inf
)
