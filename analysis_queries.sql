-- =============================================================================
-- TECH JOB MARKET INTELLIGENCE SYSTEM
-- File        : analysis_queries.sql
-- Purpose     : 30 business-focused analytical queries answering real hiring
--               questions a fresh graduate / analyst would ask of this data.
-- Concepts    : JOINs, GROUP BY, HAVING, Subqueries, CTEs, Window Functions,
--               Aggregate Functions.
-- Run AFTER   : schema.sql and insert_data.sql
-- =============================================================================

USE tech_job_market;

-- #############################################################################
-- SECTION 1: JOINS, GROUP BY & AGGREGATE FUNCTIONS
-- #############################################################################

-- -----------------------------------------------------------------------------
-- Q1. Top 10 in-demand skills (overall)
-- Concept: JOIN + GROUP BY + COUNT + ORDER BY + LIMIT
-- Business question: "Which skills should a fresher prioritize learning?"
-- -----------------------------------------------------------------------------
SELECT TOP 10
    s.skill_name,
    s.skill_category,
    COUNT(*) AS times_required
FROM job_skills js
JOIN skills s ON s.skill_id = js.skill_id
GROUP BY s.skill_id, s.skill_name, s.skill_category
ORDER BY times_required DESC



-- -----------------------------------------------------------------------------
-- Q2. Most active hiring companies (Top 10 by number of job postings)
-- Concept: JOIN + GROUP BY + COUNT + ORDER BY + LIMIT
-- Business question: "Which companies are hiring the most right now?"
-- -----------------------------------------------------------------------------
SELECT TOP 10
    c.company_name,
    c.industry,
    COUNT(*) AS total_job_postings
FROM jobs j
JOIN companies c ON c.company_id = j.company_id
GROUP BY c.company_id, c.company_name, c.industry
ORDER BY total_job_postings DESC



-- -----------------------------------------------------------------------------
-- Q3. City-wise hiring distribution
-- Concept: JOIN + GROUP BY + COUNT + aggregate percentage via subquery
-- Business question: "Where are most tech jobs located?"
-- -----------------------------------------------------------------------------
SELECT
    l.city,
    l.tech_hub_tier,
    COUNT(*) AS total_jobs,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM jobs), 2) AS pct_of_all_jobs
FROM jobs j
JOIN locations l ON l.location_id = j.location_id
GROUP BY l.location_id, l.city, l.tech_hub_tier
ORDER BY total_jobs DESC;


-- -----------------------------------------------------------------------------
-- Q4. Average, minimum and maximum salary by job role
-- Concept: GROUP BY + multiple aggregate functions (AVG, MIN, MAX)
-- Business question: "What salary can I expect for each role?"
-- -----------------------------------------------------------------------------
SELECT
    job_role,
    COUNT(*) AS job_count,
    ROUND(AVG((min_salary_lpa + max_salary_lpa) / 2), 2) AS avg_salary_lpa,
    MIN(min_salary_lpa) AS lowest_salary_lpa,
    MAX(max_salary_lpa) AS highest_salary_lpa
FROM jobs
GROUP BY job_role
ORDER BY avg_salary_lpa DESC;


-- -----------------------------------------------------------------------------
-- Q5. Remote vs Onsite vs Hybrid distribution
-- Concept: GROUP BY + COUNT + window function for percentage share
-- Business question: "How common is remote work in tech hiring?"
-- -----------------------------------------------------------------------------
SELECT
    work_mode,
    COUNT(*) AS total_jobs,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_share
FROM jobs
GROUP BY work_mode
ORDER BY total_jobs DESC;


-- -----------------------------------------------------------------------------
-- Q6. Highest paying skills (avg max salary of jobs requiring each skill)
-- Concept: JOIN + GROUP BY + HAVING + AVG
-- Business question: "Which skills command the highest pay?"
-- -----------------------------------------------------------------------------
SELECT TOP 10
    s.skill_name,
    s.skill_category,
    COUNT(*) AS jobs_requiring_skill,
    ROUND(AVG(j.max_salary_lpa), 2) AS avg_max_salary_lpa
FROM job_skills js
JOIN skills s ON s.skill_id = js.skill_id
JOIN jobs j ON j.job_id = js.job_id
GROUP BY s.skill_id, s.skill_name, s.skill_category
HAVING COUNT(*) >= 15           -- ignore rarely-required skills so the average is meaningful
ORDER BY avg_max_salary_lpa DESC



-- -----------------------------------------------------------------------------
-- Q7. Top companies hiring freshers
-- Concept: WHERE filter + GROUP BY + HAVING + COUNT
-- Business question: "Which companies are most fresher-friendly?"
-- -----------------------------------------------------------------------------
SELECT TOP 10
    c.company_name,
    c.industry,
    COUNT(*) AS fresher_friendly_openings
FROM jobs j
JOIN companies c ON c.company_id = j.company_id
WHERE j.is_fresher_friendly = 1
GROUP BY c.company_id, c.company_name, c.industry
HAVING COUNT(*) >= 5            -- only companies with a meaningful number of fresher roles
ORDER BY fresher_friendly_openings DESC



-- -----------------------------------------------------------------------------
-- Q8. Hiring trends by month
-- Concept: GROUP BY on a derived date expression + COUNT
-- Business question: "Is tech hiring growing or shrinking month over month?"
-- -----------------------------------------------------------------------------
SELECT
    FORMAT(posted_date, 'yyyy-MM') AS posting_month,
    COUNT(*) AS jobs_posted
FROM jobs
GROUP BY FORMAT(posted_date, 'yyyy-MM')
ORDER BY FORMAT(posted_date, 'yyyy-MM');


-- -----------------------------------------------------------------------------
-- Q9. Skill combinations that frequently appear together (skill pairs)
-- Concept: Self-JOIN on the bridge table + GROUP BY + COUNT
-- Business question: "If I learn Python, what should I pair it with?"
-- -----------------------------------------------------------------------------
SELECT TOP 10
    s1.skill_name AS skill_a,
    s2.skill_name AS skill_b,
    COUNT(*) AS jobs_requiring_both
FROM job_skills js1
JOIN job_skills js2
    ON js1.job_id = js2.job_id
    AND js1.skill_id < js2.skill_id      -- avoids duplicate pairs (A,B)/(B,A) and self-pairs
JOIN skills s1 ON s1.skill_id = js1.skill_id
JOIN skills s2 ON s2.skill_id = js2.skill_id
GROUP BY s1.skill_id, s2.skill_id, s1.skill_name, s2.skill_name
ORDER BY jobs_requiring_both DESC



-- -----------------------------------------------------------------------------
-- Q10. Rank companies by total number of openings (not just postings)
-- Concept: Window function RANK() + aggregate SUM
-- Business question: "Which companies have the most total open positions?"
-- -----------------------------------------------------------------------------
SELECT TOP 15
    c.company_name,
    SUM(j.num_openings) AS total_openings,
    RANK() OVER (ORDER BY SUM(j.num_openings) DESC) AS openings_rank
FROM jobs j
JOIN companies c ON c.company_id = j.company_id
GROUP BY c.company_id, c.company_name
ORDER BY openings_rank



-- #############################################################################
-- SECTION 2: HAVING CLAUSE DEEP DIVE
-- #############################################################################

-- -----------------------------------------------------------------------------
-- Q11. Companies that posted more than 40 jobs (high-volume hirers)
-- Concept: GROUP BY + HAVING
-- -----------------------------------------------------------------------------
SELECT
    c.company_name,
    COUNT(*) AS job_postings
FROM jobs j
JOIN companies c ON c.company_id = j.company_id
GROUP BY c.company_id, c.company_name
HAVING COUNT(*) > 40
ORDER BY job_postings DESC;


-- -----------------------------------------------------------------------------
-- Q12. Skills required in more than 500 job postings (core/must-learn skills)
-- Concept: GROUP BY + HAVING
-- -----------------------------------------------------------------------------
SELECT
    s.skill_name,
    COUNT(*) AS demand_count
FROM job_skills js
JOIN skills s ON s.skill_id = js.skill_id
GROUP BY s.skill_id, s.skill_name
HAVING COUNT(*) > 500
ORDER BY demand_count DESC;


-- -----------------------------------------------------------------------------
-- Q13. Cities whose average salary is above the overall company-wide average
-- Concept: GROUP BY + HAVING with a scalar subquery for comparison
-- -----------------------------------------------------------------------------
SELECT
    l.city,
    ROUND(AVG((j.min_salary_lpa + j.max_salary_lpa) / 2), 2) AS avg_city_salary
FROM jobs j
JOIN locations l ON l.location_id = j.location_id
GROUP BY l.location_id, l.city
HAVING AVG((j.min_salary_lpa + j.max_salary_lpa) / 2) >
       (SELECT AVG((min_salary_lpa + max_salary_lpa) / 2) FROM jobs)
ORDER BY avg_city_salary DESC;


-- -----------------------------------------------------------------------------
-- Q14. Job roles where average experience required is under 2 years
-- (i.e. the most "fresher-accessible" roles)
-- Concept: GROUP BY + HAVING + AVG
-- -----------------------------------------------------------------------------
SELECT
    job_role,
    ROUND(AVG(min_experience_years), 2) AS avg_min_experience,
    COUNT(*) AS job_count
FROM jobs
GROUP BY job_role
HAVING AVG(min_experience_years) < 2
ORDER BY avg_min_experience;


-- #############################################################################
-- SECTION 3: SUBQUERIES
-- #############################################################################

-- -----------------------------------------------------------------------------
-- Q15. Jobs that pay above the overall average maximum salary
-- Concept: Subquery in WHERE clause
-- -----------------------------------------------------------------------------
SELECT TOP 15
    j.job_id,
    j.job_title,
    c.company_name,
    j.max_salary_lpa
FROM jobs j
JOIN companies c ON c.company_id = j.company_id
WHERE j.max_salary_lpa > (SELECT AVG(max_salary_lpa) FROM jobs)
ORDER BY j.max_salary_lpa DESC



-- -----------------------------------------------------------------------------
-- Q16. Companies that have NEVER posted a fresher-friendly job
-- Concept: Subquery with NOT IN
-- -----------------------------------------------------------------------------
SELECT
    company_name,
    industry
FROM companies
WHERE company_id NOT IN (
    SELECT DISTINCT company_id FROM jobs WHERE is_fresher_friendly = 1
);


-- -----------------------------------------------------------------------------
-- Q17. Skills that have never been requested by any job posting
-- Concept: Subquery with NOT EXISTS (correlated subquery)
-- -----------------------------------------------------------------------------
SELECT
    s.skill_name,
    s.skill_category
FROM skills s
WHERE NOT EXISTS (
    SELECT 1 FROM job_skills js WHERE js.skill_id = s.skill_id
);


-- -----------------------------------------------------------------------------
-- Q18. The highest-paying job posting in each city
-- Concept: Correlated subquery to find the row-level max per group
-- -----------------------------------------------------------------------------
SELECT
    l.city,
    j.job_title,
    c.company_name,
    j.max_salary_lpa
FROM jobs j
JOIN locations l ON l.location_id = j.location_id
JOIN companies c ON c.company_id = j.company_id
WHERE j.max_salary_lpa = (
    SELECT MAX(j2.max_salary_lpa)
    FROM jobs j2
    WHERE j2.location_id = j.location_id
)
ORDER BY j.max_salary_lpa DESC;


-- -----------------------------------------------------------------------------
-- Q19. Companies whose average salary is in the top 10% of all companies
-- Concept: Subquery feeding into a HAVING comparison + LIMIT-based percentile cut
-- -----------------------------------------------------------------------------
SELECT TOP 10 company_name, avg_salary
FROM (
    SELECT
        c.company_name,
        ROUND(AVG((j.min_salary_lpa + j.max_salary_lpa) / 2), 2) AS avg_salary
    FROM jobs j
    JOIN companies c ON c.company_id = j.company_id
    GROUP BY c.company_id, c.company_name
) company_avg
ORDER BY avg_salary DESC
   -- top 10 out of 100 companies = top 10%


-- #############################################################################
-- SECTION 4: COMMON TABLE EXPRESSIONS (CTEs)
-- #############################################################################

-- -----------------------------------------------------------------------------
-- Q20. Month-over-month growth in job postings using a CTE + LAG()
-- Concept: CTE + Window function LAG()
-- Business question: "Is hiring accelerating or slowing down?"
-- -----------------------------------------------------------------------------
;WITH monthly_postings AS (
    SELECT
        FORMAT(posted_date, 'yyyy-MM') AS posting_month,
        COUNT(*) AS jobs_posted
    FROM jobs
    GROUP BY FORMAT(posted_date, 'yyyy-MM')
)
SELECT
    posting_month,
    jobs_posted,
    LAG(jobs_posted) OVER (ORDER BY posting_month) AS previous_month_jobs,
    jobs_posted - LAG(jobs_posted) OVER (ORDER BY posting_month) AS change_vs_previous_month
FROM monthly_postings
ORDER BY posting_month;


-- -----------------------------------------------------------------------------
-- Q21. Company-wise average salary, ranked with DENSE_RANK()
-- Concept: CTE + Window function DENSE_RANK()
-- -----------------------------------------------------------------------------
WITH company_salary AS (
    SELECT TOP 15
        c.company_id,
        c.company_name,
        ROUND(AVG((j.min_salary_lpa + j.max_salary_lpa) / 2), 2) AS avg_salary
    FROM jobs j
    JOIN companies c ON c.company_id = j.company_id
    GROUP BY c.company_id, c.company_name
)
SELECT
    company_name,
    avg_salary,
    DENSE_RANK() OVER (ORDER BY avg_salary DESC) AS salary_rank
FROM company_salary
ORDER BY salary_rank



-- -----------------------------------------------------------------------------
-- Q22. "Best skills to learn" score: combines demand + pay using two CTEs
-- Concept: Multiple CTEs joined together
-- Business question: "Which skill gives the best mix of demand and salary?"
-- -----------------------------------------------------------------------------
;WITH skill_demand AS (
    SELECT skill_id, COUNT(*) AS demand_count
    FROM job_skills
    GROUP BY skill_id
),
skill_pay AS (
    SELECT
        js.skill_id,
        ROUND(AVG(j.max_salary_lpa), 2) AS avg_pay
    FROM job_skills js
    JOIN jobs j ON j.job_id = js.job_id
    GROUP BY js.skill_id
)
SELECT TOP 10
    s.skill_name,
    s.skill_category,
    d.demand_count,
    p.avg_pay,
    -- simple combined score: normalized demand * normalized pay (illustrative, not scientific)
    ROUND(d.demand_count * p.avg_pay, 0) AS demand_pay_score
FROM skills s
JOIN skill_demand d ON d.skill_id = s.skill_id
JOIN skill_pay p ON p.skill_id = s.skill_id
WHERE d.demand_count >= 15
ORDER BY demand_pay_score DESC



-- -----------------------------------------------------------------------------
-- Q23. Cumulative (running total) job postings over time
-- Concept: CTE + Window function SUM() OVER with a frame
-- -----------------------------------------------------------------------------
;WITH monthly_postings AS (
    SELECT
        FORMAT(posted_date, 'yyyy-MM') AS posting_month,
        COUNT(*) AS jobs_posted
    FROM jobs
    GROUP BY FORMAT(posted_date, 'yyyy-MM')
)
SELECT
    posting_month,
    jobs_posted,
    SUM(jobs_posted) OVER (
    ORDER BY posting_month ASC
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
) AS cumulative_jobs_posted
FROM monthly_postings
ORDER BY posting_month;


-- #############################################################################
-- SECTION 5: WINDOW FUNCTIONS (RANK, DENSE_RANK, ROW_NUMBER, LAG, NTILE)
-- #############################################################################

-- -----------------------------------------------------------------------------
-- Q24. Top 3 highest-paying jobs WITHIN each company
-- MySQL has no QUALIFY clause, so the window function result is computed
-- in an inner query and then filtered in an outer query.
-- Concept: Window function RANK() + PARTITION BY, filtered via outer query
-- -----------------------------------------------------------------------------
SELECT TOP 30 *
FROM (
    SELECT
        c.company_name,
        j.job_title,
        j.max_salary_lpa,
        RANK() OVER (PARTITION BY j.company_id ORDER BY j.max_salary_lpa DESC) AS salary_rank_in_company
    FROM jobs j
    JOIN companies c ON c.company_id = j.company_id
) ranked
WHERE salary_rank_in_company <= 3
ORDER BY company_name, salary_rank_in_company



-- -----------------------------------------------------------------------------
-- Q25. Dense-rank skills by demand WITHIN their own category
-- Concept: Window function DENSE_RANK() + PARTITION BY
-- Business question: "What is the #1 most in-demand skill in each category?"
-- -----------------------------------------------------------------------------
SELECT *
FROM (
    SELECT
        s.skill_category,
        s.skill_name,
        COUNT(*) AS demand_count,
        DENSE_RANK() OVER (PARTITION BY s.skill_category ORDER BY COUNT(*) DESC) AS rank_in_category
    FROM job_skills js
    JOIN skills s ON s.skill_id = js.skill_id
    GROUP BY s.skill_category, s.skill_id, s.skill_name
) ranked_skills
WHERE rank_in_category = 1
ORDER BY demand_count DESC;


-- -----------------------------------------------------------------------------
-- Q26. Most recently posted job per company (latest opening)
-- Concept: Window function ROW_NUMBER() + PARTITION BY
-- -----------------------------------------------------------------------------
SELECT TOP 15 *
FROM (
    SELECT
        c.company_name,
        j.job_title,
        j.posted_date,
        ROW_NUMBER() OVER (PARTITION BY j.company_id ORDER BY j.posted_date DESC) AS recency_rank
    FROM jobs j
    JOIN companies c ON c.company_id = j.company_id
) latest_jobs
WHERE recency_rank = 1
ORDER BY posted_date DESC



-- -----------------------------------------------------------------------------
-- Q27. Month-over-month change in job postings (LAG, standalone version)
-- Concept: Window function LAG() without a CTE, for comparison
-- -----------------------------------------------------------------------------
SELECT
    posting_month,
    jobs_posted,
    jobs_posted - LAG(jobs_posted) OVER (ORDER BY posting_month) AS mom_change
FROM (
    SELECT FORMAT(posted_date, 'yyyy-MM') AS posting_month, COUNT(*) AS jobs_posted
    FROM jobs
    GROUP BY FORMAT(posted_date, 'yyyy-MM')
) m
ORDER BY posting_month;


-- -----------------------------------------------------------------------------
-- Q28. Split jobs into 4 salary quartiles using NTILE()
-- Concept: Window function NTILE() — useful for understanding salary distribution
-- -----------------------------------------------------------------------------
SELECT TOP 20
    job_role,
    max_salary_lpa,
    NTILE(4) OVER (ORDER BY max_salary_lpa) AS salary_quartile
FROM jobs
ORDER BY max_salary_lpa



-- #############################################################################
-- SECTION 6: ADDITIONAL BUSINESS ANALYSES
-- #############################################################################

-- -----------------------------------------------------------------------------
-- Q29. Average minimum experience required, by employment type
-- Concept: GROUP BY + AVG
-- -----------------------------------------------------------------------------
SELECT
    employment_type,
    COUNT(*) AS job_count,
    ROUND(AVG(min_experience_years), 2) AS avg_min_experience_years
FROM jobs
GROUP BY employment_type
ORDER BY avg_min_experience_years;


-- -----------------------------------------------------------------------------
-- Q30. Fresher-friendly job percentage by industry
-- Concept: JOIN + GROUP BY + conditional aggregation (SUM of CASE)
-- Business question: "Which industries are most welcoming to freshers?"
-- -----------------------------------------------------------------------------
SELECT
    c.industry,
    COUNT(*) AS total_jobs,
    SUM(CASE WHEN j.is_fresher_friendly = 1 THEN 1 ELSE 0 END) AS fresher_friendly_jobs,
    ROUND(100.0 * SUM(CASE WHEN j.is_fresher_friendly = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS pct_fresher_friendly
FROM jobs j
JOIN companies c ON c.company_id = j.company_id
GROUP BY c.industry
ORDER BY pct_fresher_friendly DESC;


-- -----------------------------------------------------------------------------
-- Q31. Top 5 skill pairs specifically within Data Analyst job postings
-- Concept: Self-JOIN + WHERE filter on role + GROUP BY
-- -----------------------------------------------------------------------------
SELECT TOP 5
    s1.skill_name AS skill_a,
    s2.skill_name AS skill_b,
    COUNT(*) AS jobs_requiring_both
FROM job_skills js1
JOIN job_skills js2
    ON js1.job_id = js2.job_id AND js1.skill_id < js2.skill_id
JOIN jobs j ON j.job_id = js1.job_id
JOIN skills s1 ON s1.skill_id = js1.skill_id
JOIN skills s2 ON s2.skill_id = js2.skill_id
WHERE j.job_role = 'Data Analyst'
GROUP BY s1.skill_id, s2.skill_id, s1.skill_name, s2.skill_name
ORDER BY jobs_requiring_both DESC



-- -----------------------------------------------------------------------------
-- Q32. Companies that posted jobs in every single month of the dataset
-- (consistently active hirers, not just one-time bulk posters)
-- Concept: GROUP BY + HAVING with COUNT(DISTINCT ...) + scalar subquery
-- -----------------------------------------------------------------------------
SELECT
    c.company_name,
    COUNT(DISTINCT FORMAT(j.posted_date, 'yyyy-MM')) AS active_months,
    COUNT(*) AS total_postings
FROM jobs j
JOIN companies c ON c.company_id = j.company_id
GROUP BY c.company_id, c.company_name
HAVING COUNT(DISTINCT FORMAT(j.posted_date, 'yyyy-MM')) =
       (SELECT COUNT(DISTINCT FORMAT(posted_date, 'yyyy-MM')) FROM jobs)
ORDER BY total_postings DESC;


-- -----------------------------------------------------------------------------
-- Q33. Overall summary dashboard in a single query
-- Concept: Multiple aggregate functions in one row — a quick "homepage" stat block
-- -----------------------------------------------------------------------------
SELECT
    (SELECT COUNT(*) FROM jobs) AS total_job_postings,
    (SELECT COUNT(*) FROM companies) AS total_companies,
    (SELECT COUNT(*) FROM skills) AS total_skills_tracked,
    (SELECT COUNT(*) FROM locations) AS total_cities,
    (SELECT ROUND(AVG((min_salary_lpa + max_salary_lpa) / 2), 2) FROM jobs) AS avg_salary_lpa,
    (SELECT ROUND(100.0 * SUM(CAST(is_fresher_friendly AS INT)) / COUNT(*), 2) FROM jobs) AS pct_fresher_friendly_jobs;

-- =============================================================================
-- END OF ANALYSIS QUERIES
-- =============================================================================
