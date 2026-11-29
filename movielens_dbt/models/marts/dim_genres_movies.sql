SELECT gm.genre_movie_id, gm.movie_id, gm.genre_id
FROM {{ref('stg_genres_movies')}} gm
ORDER BY gm.genre_movie_id;