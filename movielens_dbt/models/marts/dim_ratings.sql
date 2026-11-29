SELECT r.rating_id, r.user_id, r.movie_id, r.rating, r.rated_at
FROM {{ref('stg_ratings')}} r
ORDER BY r.rating_id;