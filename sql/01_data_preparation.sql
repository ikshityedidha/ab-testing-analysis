-- ============================================
-- A/B TEST ANALYSIS PROJECT
-- Data Preparation & Validation
-- ============================================
-- This script performs the data validation and cleaning steps
-- required before analyzing experiment performance. The goal is
-- to ensure that experiment assignments are valid and that
-- conversion metrics are calculated on a reliable dataset.
-- ============================================
-- 1. BASIC DATA OVERVIEW
-- ============================================

-- Understand the size of the dataset and establish
-- the baseline number of observations available
-- for analysis.

-- Total number of records

SELECT COUNT(*) AS total_rows
FROM ab_data;


-- Total unique users

SELECT COUNT(DISTINCT user_id) AS unique_users
FROM ab_data;


-- ============================================
-- 2. EXPERIMENT BALANCE CHECKS
-- ============================================

-- A/B tests should ideally distribute users
-- evenly across experiment groups. Large
-- imbalances may indicate assignment issues.

-- User distribution by experiment group

SELECT
    experiment_group,
    COUNT(*) AS users
FROM ab_data
GROUP BY experiment_group;

-- Verify that landing page exposure is balanced
-- between the two variants.


-- User distribution by landing page

SELECT
    landing_page,
    COUNT(*) AS users
FROM ab_data
GROUP BY landing_page;

-- Understand the overall distribution of
-- conversion outcomes before calculating
-- performance metrics.

-- Conversion distribution

SELECT
    converted,
    COUNT(*) AS users
FROM ab_data
GROUP BY converted;


-- ============================================
-- 3. DUPLICATE USER CHECK
-- ============================================

-- Each user should ideally appear once in the
-- experiment dataset. Duplicate users may
-- introduce bias into conversion calculations.

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT user_id) AS unique_users,
    COUNT(*) - COUNT(DISTINCT user_id) AS duplicate_rows
FROM ab_data;


-- Users appearing more than once

SELECT
    user_id,
    COUNT(*) AS occurrences
FROM ab_data
GROUP BY user_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;


-- ============================================
-- 4. MISMATCHED USER CHECK
-- ============================================

-- Users should belong to only one experiment
-- group and see only one landing page variant.
-- Users assigned to multiple variants violate
-- experiment integrity and must be removed.

-- Users assigned to multiple groups/pages

WITH mismatched_users AS (
    SELECT user_id
    FROM ab_data
    GROUP BY user_id
    HAVING COUNT(DISTINCT experiment_group) > 1
        OR COUNT(DISTINCT landing_page) > 1
)
SELECT COUNT(*) AS mismatched_users
FROM mismatched_users;


-- ============================================
-- 5. CREATE CLEAN DATASET
-- ============================================

DROP TABLE IF EXISTS ab_data_clean;

CREATE TABLE ab_data_clean AS

WITH mismatched_users AS (
    SELECT user_id
    FROM ab_data
    GROUP BY user_id
    HAVING COUNT(DISTINCT experiment_group) > 1
        OR COUNT(DISTINCT landing_page) > 1
)

SELECT a.*
FROM ab_data a
LEFT JOIN mismatched_users m
    ON a.user_id = m.user_id
WHERE m.user_id IS NULL;


-- ============================================
-- 6. CLEAN DATA VALIDATION
-- ============================================

-- Row count after cleaning

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT user_id) AS unique_users
FROM ab_data_clean;


-- Verify no mismatched users remain

WITH mismatched_users AS (
    SELECT user_id
    FROM ab_data_clean
    GROUP BY user_id
    HAVING COUNT(DISTINCT experiment_group) > 1
        OR COUNT(DISTINCT landing_page) > 1
)
SELECT COUNT(*) AS remaining_mismatches
FROM mismatched_users;


-- ============================================
-- 7. EXPERIMENT INTEGRITY CHECK
-- ============================================

-- Control should only see old_page
-- Treatment should only see new_page

SELECT
    experiment_group,
    landing_page,
    COUNT(*) AS users
FROM ab_data_clean
GROUP BY experiment_group, landing_page
ORDER BY experiment_group, landing_page;

-- ============================================
-- 8. CREATE ENRICHED ANALYSIS TABLE
-- ============================================

-- Combine experiment data with geographic
-- information to enable country-level
-- performance analysis.

DROP TABLE IF EXISTS ab_data_enriched;

CREATE TABLE ab_data_enriched AS
SELECT
    a.*,
    c.country
FROM ab_data_clean a
LEFT JOIN countries c
    ON a.user_id = c.user_id;


-- Verify row count

SELECT COUNT(*) AS total_rows
FROM ab_data_enriched;


-- Verify structure

SELECT *
FROM ab_data_enriched
LIMIT 5;


-- ============================================
-- END OF DATA PREPARATION
-- ============================================