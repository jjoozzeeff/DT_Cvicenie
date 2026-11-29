SELECT o.occupation_id, o.occupation_name
FROM {{ref('stg_occupations')}} o
ORDER BY o.occupation_id;