SELECT r.rating_id, u.user_id, m.movie_id, r.rating, r.rated_at
FROM {{ref('dim_ratings')}} r
JOIN {{ref('dim_users')}} u ON u.user_id = r.user_id
JOIN {{ref('dim_movies')}} m ON m.movie_id = r.movie_id
ORDER BY r.rating_id;