-- Nexo: produtos que pedem reposição, com dias de cobertura do estoque
-- Venda média diária dos últimos 30 dias da base; cobertura = estoque / venda diária.
WITH ultima_data AS (
    SELECT MAX(data) AS dia FROM pedidos
),
venda_30d AS (
    SELECT
        i.produto_id,
        SUM(i.quantidade) / 30.0 AS venda_diaria
    FROM itens_venda AS i
    JOIN pedidos     AS p ON p.pedido_id = i.pedido_id
    CROSS JOIN ultima_data AS u
    WHERE p.status <> 'Cancelado'
      AND p.data > date(u.dia, '-30 days')
    GROUP BY i.produto_id
)
SELECT
    pr.sku,
    pr.produto,
    pr.estoque_atual,
    pr.estoque_minimo,
    ROUND(COALESCE(v.venda_diaria, 0), 2)                         AS venda_diaria,
    CASE WHEN v.venda_diaria > 0
         THEN ROUND(pr.estoque_atual / v.venda_diaria, 0) END     AS dias_de_cobertura,
    CASE
        WHEN pr.estoque_atual <= pr.estoque_minimo THEN 'Repor já'
        WHEN pr.estoque_atual / v.venda_diaria < 15 THEN 'Repor em breve'
        ELSE 'OK'
    END                                                           AS situacao
FROM produtos AS pr
LEFT JOIN venda_30d AS v ON v.produto_id = pr.produto_id
ORDER BY (pr.estoque_atual <= pr.estoque_minimo) DESC, dias_de_cobertura;
