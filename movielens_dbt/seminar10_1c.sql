\set ON_ERROR_STOP ON
\encoding UTF8

CREATE SCHEMA IF NOT EXISTS bronze;

CREATE TABLE IF NOT EXISTS bronze.ratings(
    id TEXT,
    user_id TEXT,
    movie_id TEXT,
    rating TEXT,
    rated_at TEXT
);

CREATE TABLE IF NOT EXISTS bronze.users(
    id TEXT,
    age TEXT,
    gender TEXT,
    occupation_id TEXT,
    zip_code TEXT
);

CREATE TABLE IF NOT EXISTS bronze.movies(
    id TEXT,
    title TEXT,
    release_year TEXT
);

CREATE TABLE IF NOT EXISTS bronze.occupations(
    id TEXT,
    name TEXT
);

CREATE TABLE IF NOT EXISTS bronze.age_group(
    id TEXT,
    name TEXT
);

CREATE TABLE IF NOT EXISTS bronze.genres(
    id TEXT,
    name TEXT
);

CREATE TABLE IF NOT EXISTS bronze.genres_movies(
    id TEXT,
    movie_id TEXT,
    genre_id TEXT
);


TRUNCATE bronze.ratings,
bronze.users,
bronze.movies,
bronze.occupations,
bronze.age_group,
bronze.genres,
bronze.genres_movies;


vars:
    bronze_schema: bronze

models:
    movielens_dbt:
        staging:
            +materialized: view
            +schema: silver
        marts:
            +materialized: table
            +schema: gold
        reporting:
            +materialized: view
            +schema: reporting