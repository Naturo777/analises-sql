-- RH: faixa salarial por departamento e nível, comparada à média do departamento
-- Funções de janela sobre o resultado agregado: AVG ponderado por departamento
-- e a diferença de cada nível para essa média.
WITH ativos AS (
    SELECT departamento, nivel, salario
    FROM funcionarios
    WHERE data_desligamento IS NULL
),
por_nivel AS (
    SELECT
        departamento,
        nivel,
        COUNT(*)      AS pessoas,
        AVG(salario)  AS media,
        MIN(salario)  AS minimo,
        MAX(salario)  AS maximo
    FROM ativos
    GROUP BY departamento, nivel
)
SELECT
    departamento,
    nivel,
    pessoas,
    ROUND(minimo, 2)                                                  AS salario_min,
    ROUND(media, 2)                                                   AS salario_medio,
    ROUND(maximo, 2)                                                  AS salario_max,
    ROUND(100.0 * (media / (SUM(media * pessoas) OVER w / SUM(pessoas) OVER w) - 1), 1)
                                                                      AS vs_media_depto_pct
FROM por_nivel
WINDOW w AS (PARTITION BY departamento)
ORDER BY departamento,
         CASE nivel WHEN 'Júnior' THEN 1 WHEN 'Pleno' THEN 2 ELSE 3 END;
