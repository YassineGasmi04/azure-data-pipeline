-- 04_checks.sql
-- Data quality checks to run after the pipeline.

-- Every focus area must have rows (0 = the name differs in the Ember file)
SELECT f.area, COUNT(x.year) AS nb_rows
FROM dw.focus_area f
LEFT JOIN dw.fact_electricity x ON x.area = f.area
GROUP BY f.area
ORDER BY nb_rows;

-- Tunisia: gas vs solar vs wind share of generation since 2015
SELECT year, source, share_pct
FROM dw.fact_electricity
WHERE area = 'Tunisia' AND source IN ('Gas', 'Solar', 'Wind')
  AND year >= 2015
ORDER BY year, source;
