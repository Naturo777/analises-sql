-- Nexo: desempenho de entrega por transportadora
-- Agregação condicional (CASE dentro do SUM) e diferença de datas com julianday().
SELECT
    transportadora,
    COUNT(*)                                                         AS entregas,
    ROUND(100.0 * SUM(CASE WHEN entregue_no_prazo = 'Sim' THEN 1 ELSE 0 END)
          / COUNT(*), 1)                                             AS no_prazo_pct,
    ROUND(AVG(julianday(entregue_em) - julianday(data)), 1)          AS dias_medios_entrega,
    ROUND(AVG(CASE WHEN entregue_em > previsao_entrega
                   THEN julianday(entregue_em) - julianday(previsao_entrega) END), 1)
                                                                     AS atraso_medio_dias,
    ROUND(SUM(custo_frete - frete), 2)                               AS frete_subsidiado
FROM pedidos
WHERE status = 'Entregue'
GROUP BY transportadora
ORDER BY no_prazo_pct DESC;
