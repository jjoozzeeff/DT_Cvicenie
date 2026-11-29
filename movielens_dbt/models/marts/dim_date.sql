SELECT
    TO_CHAR(d.rated_at, 'YYYYMMDD')::INT AS date_id,
    d.rated_at,
    EXTRACT(DAY FROM d.rated_at)::INT AS day,
    EXTRACT(MONTH FROM d.rated_at)::INT AS month,
    EXTRACT(YEAR FROM d.rated_at)::INT AS year,
    EXTRACT(ISODOW FROM d.rated_at)::INT AS day_of_week,
    TO_CHAR(d.rated_at, 'FMDay') AS day_name,
    EXTRACT(WEEK FROM d.rated_at)::INT AS week,
    TO_CHAR(d.rated_at, 'FMMonth') AS month_name,
    EXTRACT(QUARTER FROM d.rated_at)::INT AS quarter
FROM (
    SELECT DISTINCT rated_at::DATE AS rated_at
    FROM {{ ref('stg_ratings') }}
    WHERE rated_at IS NOT NULL
) d
ORDER BY d.rated_at