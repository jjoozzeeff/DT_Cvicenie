SELECT
    TO_CHAR(t.rated_time, 'HH24MISS')::INT AS time_id,
    t.rated_time,
    EXTRACT(HOUR FROM t.rated_time)::INT AS hour,
    EXTRACT(MINUTE FROM t.rated_time)::INT AS minute,
    EXTRACT(SECOND FROM t.rated_time)::INT AS second,
    CASE
        WHEN EXTRACT(HOUR FROM t.rated_time) BETWEEN 6 AND 11
            THEN 'Morning'
        WHEN EXTRACT(HOUR FROM t.rated_time) BETWEEN 12 AND 17
            THEN 'Afternoon'
        WHEN EXTRACT(HOUR FROM t.rated_time) BETWEEN 18 AND 21
            THEN 'Evening'
        ELSE 'Night'
    END AS time_of_day
FROM (
    SELECT DISTINCT
        DATE_TRUNC('second', rated_at)::TIME AS rated_time
    FROM {{ ref('stg_ratings') }}
    WHERE rated_at IS NOT NULL
) t
ORDER BY t.rated_time