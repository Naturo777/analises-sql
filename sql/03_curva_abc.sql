-- Nexo: curva ABC dos produtos pela receita
-- A soma acumulada com janela classifica os produtos: A até 80% da receita,
-- B de 80% a 95% e C no restante.
WITH receita_produto AS (
    SELECT
        pr.produto,
        SUM(i.quantidade * i.preco_unitario) AS receita
    FROM itens_venda AS i
    JOIN pedidos     AS p  ON p.pedido_id  = i.pedido_id
    JOIN produtos    AS pr ON pr.produto_id = i.produto_id
    WHERE p.status <> 'Cancelado'
    GROUP BY pr.produto
),
acumulada AS (
    SELECT
        produto,
        receita,
        100.0 * receita / SUM(receita) OVER ()                       AS participacao_pct,
        100.0 * SUM(receita) OVER (ORDER BY receita DESC
                                   ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
              / SUM(receita) OVER ()                                 AS acumulado_pct
    FROM receita_produto
)
SELECT
    produto,
    ROUND(receita, 2)          AS receita,
    ROUND(participacao_pct, 1) AS participacao_pct,
    ROUND(acumulado_pct, 1)    AS acumulado_pct,
    CASE
        WHEN acumulado_pct - participacao_pct < 80 THEN 'A'
        WHEN acumulado_pct - participacao_pct < 95 THEN 'B'
        ELSE 'C'
    END                        AS classe
FROM acumulada
ORDER BY receita DESC;
