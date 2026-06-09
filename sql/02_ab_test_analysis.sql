-- ============================================
-- A/B TEST ANALYSIS FOR LANDING PAGE OPTIMIZATION
-- ============================================

-- This script evaluates experiment performance after
-- the dataset has been validated and cleaned. The goal
-- is to determine whether the redesigned landing page
-- improved conversion rates compared to the existing
-- user experience.

-- ============================================
-- 1. OVERALL CONVERSION RATE
-- ============================================
-- Establish a baseline conversion rate across the
-- entire experiment population. This provides context
-- for all subsequent performance comparisons.

SELECT
    ROUND(AVG(converted::NUMERIC) * 100, 2) AS overall_conversion_rate
FROM ab_data_clean;


-- ============================================
-- 2. CONVERSION RATE BY EXPERIMENT GROUP
-- ============================================

-- Compare the performance of the control and treatment
-- groups. This is the primary metric used to evaluate
-- whether the new landing page improved conversions.

SELECT
    experiment_group,
    COUNT(*) AS users,
    SUM(converted::INT) AS conversions,
    ROUND(AVG(converted::NUMERIC) * 100, 2) AS conversion_rate
FROM ab_data_clean
GROUP BY experiment_group;


-- ============================================
-- 3. ABSOLUTE CONVERSION LIFT
-- ============================================

-- Measure the difference in conversion rate between
-- treatment and control groups in percentage points.
-- This quantifies the direct impact of the experiment.

WITH conversion_rates AS (
    SELECT
        experiment_group,
        AVG(converted::NUMERIC) AS conversion_rate
    FROM ab_data_clean
    GROUP BY experiment_group
)

SELECT
    ROUND(
        (
            MAX(CASE WHEN experiment_group = 'treatment'
                     THEN conversion_rate END)
            -
            MAX(CASE WHEN experiment_group = 'control'
                     THEN conversion_rate END)
        ) * 100,
        2
    ) AS absolute_lift_percentage_points
FROM conversion_rates;


-- ============================================
-- 4. RELATIVE CONVERSION LIFT
-- ============================================

-- Evaluate the percentage change in conversion rate
-- relative to the control group. This metric is often
-- used by product teams when assessing experiment impact.

WITH conversion_rates AS (
    SELECT
        experiment_group,
        AVG(converted::NUMERIC) AS conversion_rate
    FROM ab_data_clean
    GROUP BY experiment_group
)

SELECT
    ROUND(
        (
            (
                MAX(CASE WHEN experiment_group = 'treatment'
                         THEN conversion_rate END)
                -
                MAX(CASE WHEN experiment_group = 'control'
                         THEN conversion_rate END)
            )
            /
            MAX(CASE WHEN experiment_group = 'control'
                     THEN conversion_rate END)
        ) * 100,
        2
    ) AS relative_lift_percentage
FROM conversion_rates;


-- ============================================
-- 5. EXPERIMENT INTEGRITY CHECK
-- ============================================

-- Verify that users in each experiment group were
-- exposed only to their intended landing page.
-- This confirms that no contamination remains after
-- the cleaning process.

SELECT
    experiment_group,
    landing_page,
    COUNT(*) AS users
FROM ab_data_clean
GROUP BY experiment_group, landing_page
ORDER BY experiment_group, landing_page;


-- ============================================
-- 6. CONVERSION / NON-CONVERSION COUNTS
-- ============================================

-- Generate conversion and non-conversion counts
-- for each experiment group. These metrics are
-- useful for validating results and can serve as
-- inputs for statistical significance testing.

SELECT
    experiment_group,
    COUNT(*) AS users,
    SUM(converted::INT) AS conversions,
    COUNT(*) - SUM(converted::INT) AS non_conversions
FROM ab_data_clean
GROUP BY experiment_group;


-- ============================================
-- 7. COUNTRY PERFORMANCE ANALYSIS
-- ============================================

-- Analyze conversion rates across countries to
-- identify geographic differences in user behavior.
-- This helps determine whether certain markets
-- exhibit stronger conversion performance.

SELECT
    country,
    COUNT(*) AS users,
    ROUND(AVG(converted::NUMERIC) * 100, 2) AS conversion_rate
FROM ab_data_enriched
GROUP BY country
ORDER BY users DESC;


-- ============================================
-- 8. COUNTRY × EXPERIMENT ANALYSIS
-- ============================================

-- Compare control and treatment performance within
-- each country. This helps identify whether the
-- treatment effect varies across geographic segments.

SELECT
    country,
    experiment_group,
    COUNT(*) AS users,
    SUM(converted::INT) AS conversions,
    ROUND(AVG(converted::NUMERIC) * 100, 2) AS conversion_rate
FROM ab_data_enriched
GROUP BY country, experiment_group
ORDER BY country, experiment_group;


-- ============================================
-- 9. COUNTRY-LEVEL LIFT ANALYSIS
-- ============================================

-- Calculate conversion lift separately for each
-- country. Segment-level lift analysis can reveal
-- whether the treatment performs better or worse
-- within specific markets.

WITH country_conversion AS (
    SELECT
        country,
        experiment_group,
        AVG(converted::NUMERIC) * 100 AS conversion_rate
    FROM ab_data_enriched
    GROUP BY country, experiment_group
)

SELECT
    country,

    ROUND(
        MAX(
            CASE
                WHEN experiment_group = 'control'
                THEN conversion_rate
            END
        ),
        2
    ) AS control_rate,

    ROUND(
        MAX(
            CASE
                WHEN experiment_group = 'treatment'
                THEN conversion_rate
            END
        ),
        2
    ) AS treatment_rate,

    ROUND(
        MAX(
            CASE
                WHEN experiment_group = 'treatment'
                THEN conversion_rate
            END
        )
        -
        MAX(
            CASE
                WHEN experiment_group = 'control'
                THEN conversion_rate
            END
        ),
        2
    ) AS lift_percentage_points

FROM country_conversion
GROUP BY country
ORDER BY country;

-- ============================================
-- BUSINESS CONCLUSION
-- ============================================

-- The outputs generated by this script are used
-- to determine whether the treatment landing page
-- outperformed the control experience and whether
-- the observed treatment effect differs by country.


-- ============================================
-- END OF ANALYSIS
-- ============================================