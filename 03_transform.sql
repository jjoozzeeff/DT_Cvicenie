
\set ON_ERROR_STOP ON
\encoding UTF8

CREATE SCHEMA IF NOT EXISTS gold;

CREATE TABLE IF NOT EXISTS gold.dim_user(
    user_id INT PRIMARY KEY,
    gender CHAR(1) NOT NULL CHECK(gender IN ('M','F')),
    zip_code VARCHAR(10),
    age_group VARCHAR(20) NOT NULL,
    occupation VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.dim_movies(
    movie_id INT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    release_year INT,
    genre_name VARCHAR(200) NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.dim_date(
    date_id INT PRIMARY KEY,
    rated_at DATE NOT NULL UNIQUE,
    day INT NOT NULL,
    month INT NOT NULL,
    year INT NOT NULL,
    day_of_week INT NOT NULL,
    day_name VARCHAR(10) NOT NULL,
    week INT NOT NULL,
    month_name VARCHAR(10) NOT NULL,
    quarter INT NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.dim_time(
    time_id INT PRIMARY KEY,
    rated_time TIME NOT NULL UNIQUE,
    hour INT NOT NULL,
    minute INT NOT NULL,
    second INT NOT NULL,
    time_of_day VARCHAR(10) NOT NULL
);

-- FACT_RATING

CREATE TABLE IF NOT EXISTS gold.fact_rating(
    rating_id INT PRIMARY KEY,
    user_id INT NOT NULL REFERENCES gold.dim_user(user_id),
    movie_id INT NOT NULL REFERENCES gold.dim_movies(movie_id),
    date_id INT NOT NULL REFERENCES gold.dim_date(date_id),
    time_id INT NOT NULL REFERENCES gold.dim_time(time_id),
    rating NUMERIC(2,1) NOT NULL CHECK(rating BETWEEN 1 AND 5),
    rating_count INT NOT NULL,
    rating_percentage INT NOT NULL
);

-- Indexy na cudzie kľúče

CREATE INDEX IF NOT EXISTS idx_fact_rating_user
    ON gold.fact_rating(user_id);

CREATE INDEX IF NOT EXISTS idx_fact_rating_movie
    ON gold.fact_rating(movie_id);

CREATE INDEX IF NOT EXISTS idx_fact_rating_date
    ON gold.fact_rating(date_id);

CREATE INDEX IF NOT EXISTS idx_fact_rating_time
    ON gold.fact_rating(time_id);

BEGIN;

TRUNCATE gold.fact_rating,
gold.dim_user,
gold.dim_movies,
gold.dim_date,
gold.dim_time;

-- DIM_USER

INSERT INTO gold.dim_user(
    user_id,
    gender,
    zip_code,
    age_group,
    occupation
)
SELECT
    u.user_id,
    u.gender,
    u.zip_code,
    COALESCE(a.age_group_name, 'unknown'),
    COALESCE(o.occupation_name, 'unknown')
FROM silver.stg_users u
LEFT JOIN silver.stg_age_groups a
    ON a.age_group_id = u.age
LEFT JOIN silver.stg_occupations o
    ON o.occupation_id = u.occupation_id
ORDER BY u.user_id;

-- DIM_MOVIES

INSERT INTO gold.dim_movies(
    movie_id,
    title,
    release_year,
    genre_name
)
SELECT
    m.movie_id,
    m.title,
    m.release_year,
    COALESCE(g.genre_name, 'unknown')
FROM silver.stg_movies m
LEFT JOIN (
    SELECT
        gm.movie_id,
        STRING_AGG(
            g.genre_name, ', '
            ORDER BY g.genre_name
        ) AS genre_name
    FROM silver.stg_genres_movies gm
    JOIN silver.stg_genres g
        ON g.genre_id = gm.genre_id
    GROUP BY gm.movie_id
) g ON g.movie_id = m.movie_id
ORDER BY m.movie_id;

-- DIM_DATE

INSERT INTO gold.dim_date(
    date_id,
    rated_at,
    day,
    month,
    year,
    day_of_week,
    day_name,
    week,
    month_name,
    quarter
)
SELECT
    TO_CHAR(d.rated_at, 'YYYYMMDD')::INT,
    d.rated_at,
    EXTRACT(DAY FROM d.rated_at)::INT,
    EXTRACT(MONTH FROM d.rated_at)::INT,
    EXTRACT(YEAR FROM d.rated_at)::INT,
    EXTRACT(ISODOW FROM d.rated_at)::INT,
    TO_CHAR(d.rated_at, 'FMDay'),
    EXTRACT(WEEK FROM d.rated_at)::INT,
    TO_CHAR(d.rated_at, 'FMMonth'),
    EXTRACT(QUARTER FROM d.rated_at)::INT
FROM (
    SELECT DISTINCT rated_at::DATE AS rated_at
    FROM silver.stg_ratings
) d
ORDER BY d.rated_at;

-- DIM_TIME

INSERT INTO gold.dim_time(
    time_id,
    rated_time,
    hour,
    minute,
    second,
    time_of_day
)
SELECT
    TO_CHAR(t.rated_time, 'HH24MISS')::INT,
    t.rated_time,
    EXTRACT(HOUR FROM t.rated_time)::INT,
    EXTRACT(MINUTE FROM t.rated_time)::INT,
    EXTRACT(SECOND FROM t.rated_time)::INT,
    CASE
        WHEN EXTRACT(HOUR FROM t.rated_time) BETWEEN 6 AND 11
            THEN 'Morning'
        WHEN EXTRACT(HOUR FROM t.rated_time) BETWEEN 12 AND 17
            THEN 'Afternoon'
        WHEN EXTRACT(HOUR FROM t.rated_time) BETWEEN 18 AND 21
            THEN 'Evening'
        ELSE 'Night'
    END
FROM (
    SELECT DISTINCT
        DATE_TRUNC('second', rated_at)::TIME AS rated_time
    FROM silver.stg_ratings
) t
ORDER BY t.rated_time;

-- FACT_RATING

INSERT INTO gold.fact_rating(
    rating_id,
    user_id,
    movie_id,
    date_id,
    time_id,
    rating,
    rating_count,
    rating_percentage
)
SELECT
    r.rating_id,
    r.user_id,
    r.movie_id,
    TO_CHAR(r.rated_at, 'YYYYMMDD')::INT,
    TO_CHAR(r.rated_at, 'HH24MISS')::INT,
    r.rating,
    COUNT(*) OVER(PARTITION BY r.movie_id)::INT,
    ROUND((r.rating / 5.0) * 100)::INT
FROM silver.stg_ratings r
ORDER BY r.rating_id;

COMMIT;

-- Kontrola dát

SELECT * FROM gold.dim_user LIMIT 10;

SELECT * FROM gold.dim_movies LIMIT 10;

SELECT * FROM gold.dim_date LIMIT 10;

SELECT * FROM gold.dim_time LIMIT 10;

SELECT * FROM gold.fact_rating LIMIT 10;

SELECT COUNT(*) AS total_ratings
FROM gold.fact_rating;
