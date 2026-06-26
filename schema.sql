-- Create a fresh database and switch to it
IF DB_ID('tech_job_market') IS NOT NULL
BEGIN
    ALTER DATABASE tech_job_market SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE tech_job_market;
END;
GO

CREATE DATABASE tech_job_market;
GO

USE tech_job_market;
GO

CREATE TABLE locations (
    location_id     INT IDENTITY(1,1) PRIMARY KEY,
    city            VARCHAR(100) NOT NULL UNIQUE,
    state           VARCHAR(100) NOT NULL,
    country         VARCHAR(100) NOT NULL DEFAULT 'India',
    tech_hub_tier   VARCHAR(20) NOT NULL
);

CREATE TABLE companies (
    company_id          INT IDENTITY(1,1) PRIMARY KEY,
    company_name        VARCHAR(150) NOT NULL UNIQUE,
    industry            VARCHAR(100) NOT NULL,
    company_size        VARCHAR(50) NOT NULL,
    headquarters_city   VARCHAR(100) NOT NULL,
    founded_year        INT NOT NULL,
    company_type        VARCHAR(50) NOT NULL
);

CREATE TABLE skills (
    skill_id        INT IDENTITY(1,1) PRIMARY KEY,
    skill_name      VARCHAR(100) NOT NULL UNIQUE,
    skill_category  VARCHAR(50) NOT NULL
);

CREATE TABLE jobs (
    job_id                      INT IDENTITY(1,1) PRIMARY KEY,
    company_id                 INT NOT NULL,
    location_id                INT NOT NULL,
    job_title                  VARCHAR(150) NOT NULL,
    job_role                   VARCHAR(100) NOT NULL,
    experience_level           VARCHAR(40) NOT NULL,
    min_experience_years       DECIMAL(3,1) NOT NULL,
    max_experience_years       DECIMAL(3,1) NOT NULL,
    employment_type            VARCHAR(30) NOT NULL,
    work_mode                  VARCHAR(20) NOT NULL,
    min_salary_lpa             DECIMAL(6,2) NOT NULL,
    max_salary_lpa             DECIMAL(6,2) NOT NULL,
    num_openings               INT NOT NULL,
    is_fresher_friendly        BIT NOT NULL DEFAULT 0,
    posted_date                DATE NOT NULL,
    application_deadline       DATE NOT NULL,
    job_status                 VARCHAR(20) NOT NULL,

    CONSTRAINT fk_jobs_company
        FOREIGN KEY (company_id)
        REFERENCES companies(company_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_jobs_location
        FOREIGN KEY (location_id)
        REFERENCES locations(location_id)
        ON DELETE CASCADE,

    CONSTRAINT chk_salary_range
        CHECK (max_salary_lpa >= min_salary_lpa),

    CONSTRAINT chk_experience_range
        CHECK (max_experience_years >= min_experience_years)
);

CREATE TABLE job_skills (
    job_id         INT NOT NULL,
    skill_id       INT NOT NULL,
    is_mandatory   BIT NOT NULL DEFAULT 1,

    PRIMARY KEY (job_id, skill_id),

    CONSTRAINT fk_job_skills_job
        FOREIGN KEY (job_id)
        REFERENCES jobs(job_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_job_skills_skill
        FOREIGN KEY (skill_id)
        REFERENCES skills(skill_id)
        ON DELETE CASCADE
);

CREATE INDEX idx_jobs_company
ON jobs(company_id);

CREATE INDEX idx_jobs_location
ON jobs(location_id);

CREATE INDEX idx_jobs_role
ON jobs(job_role);

CREATE INDEX idx_jobs_posted_date
ON jobs(posted_date);

CREATE INDEX idx_jobs_work_mode
ON jobs(work_mode);

CREATE INDEX idx_jobs_fresher
ON jobs(is_fresher_friendly);

CREATE INDEX idx_job_skills_skill
ON job_skills(skill_id);
GO