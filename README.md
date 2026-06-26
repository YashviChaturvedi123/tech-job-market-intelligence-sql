# 🧠 Tech Job Market Intelligence System

A beginner-friendly, end-to-end **SQL analytics project** that models and analyzes hiring trends in the technology job market — built specifically with a **fresh graduate's job search** in mind.

> **Stack:** MySQL 8.0+ (also tested on MariaDB 10.11) · Pure SQL — no external tools required.

---

## 📌 1. Business Problem

Every year, thousands of fresh graduates enter the tech job market without a clear picture of:

- Which **skills** are actually in demand right now
- Which **companies** and **cities** are hiring the most
- What **salary** they can realistically expect for a given role
- Whether **remote work** is common or rare
- Which **skill combinations** make a candidate more employable

This project simulates a real hiring database — 5,000 job postings across 100 companies, 20 cities, and 50 skills — and uses pure SQL to turn that raw data into **actionable hiring intelligence**. It answers the exact questions a fresher would ask before applying: *"What should I learn next, and where should I apply?"*

---

## 🗄️ 2. Database Design

The database is normalized to **Third Normal Form (3NF)** to avoid data redundancy and keep updates safe and simple — a key concept interviewers look for.

| Table | Rows | Description |
|---|---|---|
| `companies` | 100 | Company name, industry, size, HQ city, founding year, type |
| `locations` | 20 | City, state, country, Tier-1/Tier-2 tech-hub classification |
| `skills` | 50 | Skill name and category (Programming, Cloud & DevOps, Data & AI, etc.) |
| `jobs` | 5,000 | The core fact table — one row per job posting |
| `job_skills` | 23,185 | Bridge table resolving the many-to-many link between `jobs` and `skills` |

### Why this design?

- **`companies`** and **`locations`** are dimension tables referenced by `jobs` via foreign keys — this avoids repeating company/city details on every single job row.
- **`jobs` ↔ `skills`** is a classic **many-to-many** relationship (one job needs many skills, one skill is needed by many jobs), which is why the **`job_skills`** junction table exists with a composite primary key `(job_id, skill_id)`.
- Every foreign key relationship is enforced at the database level, so it's impossible to insert a job for a company or city that doesn't exist.

### ER Diagram (description)

```
companies (1) ─────────< (M) jobs (M) >───────── job_skills >───────── (M) skills
                              │
                              │ (M)
                              ∨
                          locations (1)
```

- One **company** posts many **jobs** → `companies.company_id` → `jobs.company_id`
- One **location** hosts many **jobs** → `locations.location_id` → `jobs.location_id`
- One **job** requires many **skills**, and one **skill** appears in many **jobs**, resolved through `job_skills` → `jobs.job_id` / `skills.skill_id`

*(A rendered diagram image can be dropped into `screenshots/er_diagram.png` — see the `screenshots/` folder note.)*

---

## 📁 3. Project Structure

```
Tech-Job-Market-Intelligence/
│
├── datasets/                  # Raw synthetic data, also provided as CSVs
│   ├── companies.csv
│   ├── locations.csv
│   ├── skills.csv
│   ├── jobs.csv
│   └── job_skills.csv
│
├── sql/
│   ├── schema.sql             # Table creation, constraints, indexes
│   ├── insert_data.sql        # Populates all 5 tables (batched INSERTs)
│   └── analysis_queries.sql   # 33 commented business analysis queries
│
├── screenshots/                # Add your own query-result screenshots here
│
└── README.md
```

---

## 🚀 4. How to Run This Project

1. Install MySQL (8.0+) or MariaDB and open a MySQL client (CLI, MySQL Workbench, or DBeaver).
2. Run the schema file to create the database and tables:
   ```bash
   mysql -u root -p < sql/schema.sql
   ```
3. Load the synthetic data:
   ```bash
   mysql -u root -p < sql/insert_data.sql
   ```
4. Run the analysis queries (or open the file in Workbench and run query-by-query):
   ```bash
   mysql -u root -p tech_job_market < sql/analysis_queries.sql
   ```

✅ This project was fully tested end-to-end on a live MariaDB 10.11 instance — schema creation, data load (5,000 jobs / 100 companies / 50 skills / 20 cities / 23,185 skill-links), and **all 33 analysis queries** executed without errors.

---

## 🧩 5. SQL Concepts Used

| Concept | Where it's used |
|---|---|
| **Multi-table JOINs** | Almost every query — connecting jobs to companies, locations, and skills |
| **GROUP BY** | Aggregating jobs by city, role, company, month, skill |
| **HAVING** | Filtering grouped results (e.g., companies with >40 postings, skills required >500 times) |
| **Subqueries** (scalar, correlated, `NOT IN`, `NOT EXISTS`) | Comparing against averages, finding companies with zero fresher jobs, per-city salary leaders |
| **CTEs (`WITH`)** | Monthly trend analysis, multi-step "demand + pay" scoring, cumulative totals |
| **Window Functions** | `RANK()`, `DENSE_RANK()`, `ROW_NUMBER()`, `LAG()`, `NTILE()` — company rankings, per-category top skills, latest postings, month-over-month change, salary quartiles |
| **Aggregate Functions** | `COUNT`, `AVG`, `SUM`, `MIN`, `MAX` throughout |
| **Self-JOINs** | Finding which skill pairs frequently appear together in the same job |
| **Conditional Aggregation** | `SUM(CASE WHEN ...)` to compute fresher-friendly percentages by industry |

The query file is organized into 6 clearly labeled sections so it's easy to study and present one concept at a time.

---

## 💡 6. Key Insights (from this dataset)

*(Computed directly from the generated dataset — your numbers will differ slightly each time you regenerate the data, since it's randomized.)*

**Top 5 in-demand skills:** SQL (2,216 postings), Python (1,844), Git (1,449), REST API (1,102), Linux (936)
→ *SQL and Python dominate demand across almost every tech role, not just Data roles — reinforcing why they're the right starting point for freshers.*

**Highest-paying skills (avg. of max salary offered):** PyTorch (₹14.9 LPA), Machine Learning (₹14.3 LPA), Deep Learning (₹14.2 LPA), Scikit-learn (₹14.2 LPA), TensorFlow (₹14.1 LPA)
→ *AI/ML skills consistently command the highest pay ceiling, even though they're required less often than SQL/Python — a smaller but more lucrative market.*

**Work mode split:** Onsite 44.5%, Hybrid 36.2%, Remote 19.2%
→ *Fully remote roles remain the minority in this market; hybrid has become the realistic middle ground.*

**Avg. salary by role (highest to lowest):** ML Engineer (₹10.9 LPA) > Data Scientist (₹9.8) > Data Engineer (₹9.1) > DevOps Engineer (₹9.1) > ... > Software Engineer (₹6.9) > Research Analyst (₹6.1)
→ *Specialized data/ML roles out-earn generalist Software Engineer roles, even at similar seniority.*

**City-wise hiring:** Hiring is concentrated in Tier-1 hubs (Noida, Chennai, New Delhi, Pune, Bengaluru lead the pack), with ~70% of all postings in Tier-1 cities — but Tier-2 cities like Indore and Coimbatore still offer a meaningful share of openings.

**Fresher-friendliness:** ~56% of all job postings in this dataset are explicitly fresher-friendly — a deliberately optimistic but realistic skew, since this project is framed around entry-level hiring.

**Most common skill pair:** Python + SQL appear together far more than any other combination — the single highest-leverage pair for a fresher to learn together.

---

## 🎤 7. How to Explain This Project in an Interview (Under 5 Minutes)

1. **The problem (30 sec):** "Freshers don't know what to learn or where to apply — I built a database that answers that with data, not guesswork."
2. **The design (1 min):** "It's a normalized schema — companies and locations are dimension tables, jobs is the fact table, and job_skills resolves the many-to-many relationship between jobs and skills."
3. **The scale (30 sec):** "5,000 job postings, 100 companies, 50 skills, 20 cities, fully linked with foreign keys and constraints."
4. **The analysis (2 min):** "I wrote 33 queries covering joins, GROUP BY/HAVING, subqueries, CTEs, and window functions — for example, I used `DENSE_RANK()` to find the #1 in-demand skill in each category, and a self-JOIN to find which skills are most often required together."
5. **The insight (1 min):** "The biggest takeaway: SQL and Python are required everywhere, but ML/AI skills pay the highest premium — so I'd recommend a fresher build a Python+SQL foundation, then specialize."

---

## 📸 8. Screenshots

The `screenshots/` folder is where you should save your own result screenshots after running the queries in MySQL Workbench, DBeaver, or phpMyAdmin (e.g. the Top 10 Skills bar result, the company ranking table, the monthly trend output). This makes the project portfolio-ready — recruiters and interviewers like to see actual query output, not just code.

---

## ⚠️ Note on the Data

All companies, job postings, and figures in this project are **synthetically generated** for learning and portfolio purposes. They are not real job listings or real companies — the focus is on demonstrating SQL skills using a realistic, large-scale, properly normalized dataset.
