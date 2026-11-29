SELECT u.age_group, COUNT(*) AS rating_count,
ROUND(AVG(r.rating),2) AS avg_rating
FROM {{ref('fact_ratings')}} r
JOIN {{ref('dim_users')}} u ON r.user_id = u.user_id
GROUP BY u.age_group;