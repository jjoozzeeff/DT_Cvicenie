SELECT
    r.rating_id,
    u.user_id,
    m.movie_id,
    d.date_id,
    t.time_id,
    r.rating,
    r.rated_at,
    COUNT(*) OVER(PARTITION BY r.movie_id)::INT AS rating_count,
    ROUND((r.rating / 5.0) * 100)::INT AS rating_percentage
FROM {{ ref('stg_ratings') }} r
JOIN {{ ref('dim_users') }} u ON u.user_id = r.user_id
JOIN {{ ref('dim_movies') }} m ON m.movie_id = r.movie_id
JOIN {{ ref('dim_date') }} d ON d.rated_at = r.rated_at::DATE
JOIN {{ ref('dim_time') }} t ON t.rated_time = DATE_TRUNC('second', r.rated_at)::TIME
ORDER BY r.rating_id