# A/B Test Analysis for Landing Page Optimization

## Project Overview

This project analyzes an A/B test conducted to evaluate the performance of a redesigned landing page. The objective was to determine whether the new page improved user conversion rates compared to the existing version.

## Dataset

Source: Kaggle A/B Testing Dataset

The dataset contains approximately 294,000 user interactions and includes:

* User assignment (Control vs Treatment)
* Landing page variant
* Conversion outcome
* Country information

## Data Validation

Several validation checks were performed before analysis:

* Verified experiment group distribution
* Verified landing page assignment
* Checked conversion value distribution
* Identified duplicate users
* Investigated conflicting experiment assignments

## Data Cleaning

The dataset contained 3,893 users assigned to conflicting experiment variants.

To preserve experiment integrity:

* Conflicting users were removed
* A cleaned analysis table was created
* Country data was joined to create an enriched dataset

Final analysis dataset: 286,696 users.

## SQL Analysis

Key metrics calculated using PostgreSQL:

* Overall conversion rate
* Conversion rate by experiment group
* Absolute conversion lift
* Relative conversion lift
* Country-level conversion performance

## Dashboard

Power BI dashboard includes:

* Total users
* Total conversions
* Overall conversion rate
* Relative lift
* Conversion rate by experiment group
* Conversion rate by country

## Key Findings

| Metric                    | Value                   |
| ------------------------- | ----------------------- |
| Overall Conversion Rate   | 11.94%                  |
| Control Conversion Rate   | 12.02%                  |
| Treatment Conversion Rate | 11.87%                  |
| Absolute Lift             | -0.15 percentage points |
| Relative Lift             | -1.21%                  |

Country conversion rates:

| Country | Conversion Rate |
| ------- | --------------- |
| UK      | 12.04%          |
| US      | 11.94%          |
| CA      | 11.56%          |

## Recommendation

The treatment landing page underperformed the control page, generating a conversion rate of 11.87% compared to 12.02% for the existing experience.

Given the observed negative lift (-1.21%), the redesigned landing page should not be rolled out.
