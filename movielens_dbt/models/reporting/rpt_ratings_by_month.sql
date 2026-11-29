SELECT d.year, d.month, d.month_name, COUNT(*) AS rating_count,
ROUND(AVG(r.rating),2) AS avg_rating
FROM {{ref('fact_ratings')}} r
JOIN {{ref('dim_date')}} d ON r.date_id = d.date_id
GROUP BY d.year, d.month, d.month_name
ORDER BY d.year, d.month;