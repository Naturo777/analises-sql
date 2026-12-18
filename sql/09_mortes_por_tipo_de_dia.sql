-- PRF: acidentes e mortes por dia em dias úteis, fins de semana e feriadões
-- Junta 632 mil acidentes ao calendário e divide pelo número de dias de cada tipo,
-- para comparar médias diárias, e não totais.
WITH por_dia AS (
    SELECT
        c.data,
        c.tipo_dia,
        COUNT(a.id)              AS acidentes,
        COALESCE(SUM(a.mortos), 0) AS mortos
    FROM calendario AS c
    LEFT JOIN acidentes AS a ON a.data = c.data
    GROUP BY c.data, c.tipo_dia
)
SELECT
    tipo_dia,
    COUNT(*)                          AS dias,
    ROUND(AVG(acidentes), 1)          AS acidentes_por_dia,
    ROUND(AVG(mortos), 1)             AS mortos_por_dia,
    ROUND(100.0 * SUM(mortos) / SUM(acidentes), 2) AS mortos_por_100_acidentes
FROM por_dia
GROUP BY tipo_dia
ORDER BY mortos_por_dia DESC;
