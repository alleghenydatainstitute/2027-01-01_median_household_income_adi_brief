# 2027-01-01_median_household_income_adi_brief
# ADI | Allegheny County Median Household Income

**Publication date:** January 4, 2027

## Research question

How have inflation-adjusted median household incomes and
racial income gaps changed in Allegheny County from 2009
to 2024?

## Key finding

The White–Black median household income gap widened from
$38,049 to $44,143 in constant 2024 dollars, an increase
of $6,094 (16%).

This widening remained statistically significant after
the Holm correction for multiple comparisons.

## Data and methodology

- Geography: Allegheny County, Pennsylvania (GEOID 42003).
- ACS five-year periods: 2005–2009, 2010–2014,
  2015–2019, and 2020–2024.
- Census tables: B19013 and B19013A–I.
- Observations: 40, all verified and usable.
- Inflation adjustment: BLS R-CPI-U-RS, constant 2024 dollars.
- Confidence level: 90%.
- Gap benchmark: White-alone households.
- Six racial gap comparisons, with Holm-adjusted p-values.
- Statistical tests use an approximate independence assumption.

Households are classified by the race or ethnicity of the
householder. Hispanic ethnicity overlaps racial categories.

The visualization presents selected groups for readability.
All ten Census table groups are retained in the dataset.

Results describe statistical trends, not causal relationships.

## Project structure

| Directory | Purpose |
|---|---|
| R/ | Data extraction, analysis, visualization |
| sql/ | PostgreSQL research query |
| data/raw/ | Original database extract |
| data/processed/ | Analytical datasets |
| assets/ | ADI branding |
| outputs/ | Publication-ready visualization |
| docs/ | Research brief |

## Reproducibility

This project uses R 4.6.0 and renv.

After cloning the repository, restore the package environment:

```r
renv::restore()
```

Reproduce the analysis and visualization using the included
database extract:

```r
source("R/02_analyze_income.R")
source("R/03_visualize.R")
```

Authorized database users may refresh the extract with:

```r
source("R/01_extract_data.R")
```

Database access requires local connection configuration and
credentials stored securely in keyring.

## Visualization

![Median household income](outputs/adi_median_household_income.png)

## Sources

- Allegheny Data Institute PostgreSQL database
- [U.S. Census Bureau — ACS](https://www.census.gov/programs-surveys/acs)
- [BLS — R-CPI-U-RS](https://www.bls.gov/cpi/research-series/r-cpi-u-rs-home.htm)

## Organization

[Allegheny Data Institute](https://alleghenydata.org/)