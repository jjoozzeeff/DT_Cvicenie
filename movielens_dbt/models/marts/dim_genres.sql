SELECT g.genre_id, g.genre_name
FROM {{ref('stg_genres')}} g
ORDER BY g.genre_id;