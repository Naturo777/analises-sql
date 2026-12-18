-- Nexo: receita, custos, despesas e lucro líquido por mês
-- Junta vendas, fretes e despesas operacionais em uma DRE simplificada.
-- Pedidos cancelados ficam de fora.
WITH vendas AS (
    SELECT
        substr(p.data, 1, 7)                               AS mes,
        SUM(i.quantidade * i.preco_unitario)               AS receita,
        SUM(i.quantidade * i.custo_unitario)               AS custo_mercadoria
    FROM itens_venda AS i
    JOIN pedidos     AS p ON p.pedido_id = i.pedido_id
    WHERE p.status <> 'Cancelado'
    GROUP BY mes
),
fretes AS (
    SELECT
        substr(data, 1, 7)                                 AS mes,
        SUM(frete)                                         AS frete_cobrado,
        SUM(custo_frete)                                   AS frete_pago,
        COUNT(*)                                           AS pedidos
    FROM pedidos
    WHERE status <> 'Cancelado'
    GROUP BY mes
),
gastos AS (
    SELECT substr(data, 1, 7) AS mes, SUM(valor) AS despesas
    FROM despesas
    GROUP BY mes
)
SELECT
    v.mes,
    f.pedidos,
    ROUND(v.receita + f.frete_cobrado, 2)                  AS receita_bruta,
    ROUND(v.custo_mercadoria + f.frete_pago, 2)            AS custos_variaveis,
    ROUND(COALESCE(g.despesas, 0), 2)                      AS despesas,
    ROUND(v.receita + f.frete_cobrado
          - v.custo_mercadoria - f.frete_pago
          - COALESCE(g.despesas, 0), 2)                    AS lucro_liquido,
    ROUND(100.0 * (v.receita + f.frete_cobrado
          - v.custo_mercadoria - f.frete_pago
          - COALESCE(g.despesas, 0))
          / (v.receita + f.frete_cobrado), 1)              AS margem_liquida_pct
FROM vendas      AS v
JOIN fretes      AS f ON f.mes = v.mes
LEFT JOIN gastos AS g ON g.mes = v.mes
ORDER BY v.mes;
