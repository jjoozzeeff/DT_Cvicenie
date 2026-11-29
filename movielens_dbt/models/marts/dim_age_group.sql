SELECT a.age_group_id, a.age_group_name
FROM {{ref('stg_age_group')}} a
ORDER BY a.age_group_id;