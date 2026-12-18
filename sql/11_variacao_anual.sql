-- PRF: evolução anual de acidentes e mortes, com variação sobre o ano anterior
-- LAG() traz o valor do ano anterior para a mesma linha.
WITH por_ano AS (
    SELECT
        substr(data, 1, 4)   AS ano,
        COUNT(*)             AS acidentes,
        SUM(mortos)          AS mortos,
        SUM(feridos_graves)  AS feridos_graves
    FROM acidentes
    GROUP BY ano
)
SELECT
    ano,
    acidentes,
    ROUND(100.0 * (acidentes - LAG(acidentes) OVER (ORDER BY ano))
          / LAG(acidentes) OVER (ORDER BY ano), 1)  AS acidentes_var_pct,
    mortos,
    ROUND(100.0 * (mortos - LAG(mortos) OVER (ORDER BY ano))
          / LAG(mortos) OVER (ORDER BY ano), 1)     AS mortos_var_pct,
    feridos_graves,
    ROUND(100.0 * mortos / acidentes, 2)            AS mortos_por_100_acidentes
FROM por_ano
ORDER BY ano;
