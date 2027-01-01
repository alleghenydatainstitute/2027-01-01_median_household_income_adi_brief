SELECT
    geoid,
    period_start,
    period_end,
    table_code,
    group_code,
    group_label,
    source_estimate,
    source_moe90,
    source_dollar_year,
    inflation_factor,
    adjusted_estimate,
    adjusted_moe90,
    target_dollar_year,
    review_state,
    validation
FROM demographics.median_household_income
WHERE geoid = '42003'
    AND geography_type = 'county'
    AND revision = 'v1'
    AND period_end IN (2009, 2014, 2019, 2024)
ORDER BY period_end, group_code;
