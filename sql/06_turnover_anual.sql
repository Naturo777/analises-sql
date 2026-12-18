-- RH: turnover anual por departamento
-- CTE recursiva gera os anos; turnover = desligamentos / headcount médio
-- (média entre o início e o fim do ano).
WITH RECURSIVE anos(ano) AS (
    SELECT 2022
    UNION ALL
    SELECT ano + 1 FROM anos WHERE ano < 2025
),
quadro AS (
    SELECT
        a.ano,
        f.departamento,
        SUM(CASE WHEN f.data_admissao < a.ano || '-01-01'
                  AND (f.data_desligamento IS NULL OR f.data_desligamento >= a.ano || '-01-01')
                 THEN 1 ELSE 0 END)                                AS ativos_inicio,
        SUM(CASE WHEN f.data_admissao <= a.ano || '-12-31'
                  AND (f.data_desligamento IS NULL OR f.data_desligamento > a.ano || '-12-31')
                 THEN 1 ELSE 0 END)                                AS ativos_fim,
        SUM(CASE WHEN substr(f.data_desligamento, 1, 4) = CAST(a.ano AS TEXT)
                 THEN 1 ELSE 0 END)                                AS desligamentos,
        SUM(CASE WHEN substr(f.data_desligamento, 1, 4) = CAST(a.ano AS TEXT)
                  AND f.tipo_desligamento = 'Voluntário'
                 THEN 1 ELSE 0 END)                                AS pedidos_demissao
    FROM anos AS a
    CROSS JOIN funcionarios AS f
    GROUP BY a.ano, f.departamento
)
SELECT
    CAST(ano AS TEXT)                                              AS ano,
    departamento,
    ativos_fim                                                     AS headcount_fim,
    desligamentos,
    ROUND(100.0 * desligamentos / ((ativos_inicio + ativos_fim) / 2.0), 1) AS turnover_pct,
    ROUND(100.0 * pedidos_demissao / NULLIF(desligamentos, 0), 1) AS voluntario_pct
FROM quadro
ORDER BY ano, turnover_pct DESC;
