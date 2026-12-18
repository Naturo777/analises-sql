-- RH: absenteísmo por departamento em 2025, separado por tipo de ausência
-- Pivot com SUM(CASE ...) e taxa sobre os dias úteis possíveis (~250 por pessoa).
WITH ausencias_2025 AS (
    SELECT a.matricula, a.tipo, a.dias, f.departamento
    FROM ausencias     AS a
    JOIN funcionarios  AS f ON f.matricula = a.matricula
    WHERE a.data BETWEEN '2025-01-01' AND '2025-12-31'
),
ativos_2025 AS (
    SELECT departamento, COUNT(*) AS pessoas
    FROM funcionarios
    WHERE data_admissao <= '2025-12-31'
      AND (data_desligamento IS NULL OR data_desligamento >= '2025-01-01')
    GROUP BY departamento
)
SELECT
    t.departamento,
    t.pessoas,
    SUM(CASE WHEN a.tipo = 'Atestado médico'     THEN a.dias ELSE 0 END) AS dias_atestado,
    SUM(CASE WHEN a.tipo = 'Falta injustificada' THEN a.dias ELSE 0 END) AS dias_falta,
    SUM(CASE WHEN a.tipo = 'Licença'             THEN a.dias ELSE 0 END) AS dias_licenca,
    ROUND(1.0 * COALESCE(SUM(a.dias), 0) / t.pessoas, 1)                 AS dias_por_pessoa,
    ROUND(100.0 * COALESCE(SUM(a.dias), 0) / (t.pessoas * 250), 2)       AS absenteismo_pct
FROM ativos_2025 AS t
LEFT JOIN ausencias_2025 AS a ON a.departamento = t.departamento
GROUP BY t.departamento, t.pessoas
ORDER BY absenteismo_pct DESC;
