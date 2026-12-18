-- PRF: as 15 rodovias por estado com mais mortes, e o peso de cada uma no estado
-- HAVING filtra grupos pequenos; a janela calcula a participação no total da UF.
WITH por_rodovia AS (
    SELECT
        uf,
        'BR-' || printf('%03d', br) AS rodovia,
        COUNT(*)                    AS acidentes,
        SUM(mortos)                 AS mortos
    FROM acidentes
    WHERE br IS NOT NULL
    GROUP BY uf, br
    HAVING COUNT(*) >= 500
)
SELECT *
FROM (
    SELECT
        RANK() OVER (ORDER BY mortos DESC)                             AS posicao,
        uf,
        rodovia,
        acidentes,
        mortos,
        ROUND(100.0 * mortos / acidentes, 2)                           AS mortos_por_100_acidentes,
        ROUND(100.0 * mortos / SUM(mortos) OVER (PARTITION BY uf), 1)  AS pct_das_mortes_da_uf
    FROM por_rodovia
)
WHERE posicao <= 15
ORDER BY posicao;
