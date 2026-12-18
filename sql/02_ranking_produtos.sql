-- Nexo: ranking de produtos por lucro bruto, no geral e dentro da categoria
-- RANK() sem partição dá a posição geral; com PARTITION BY, a posição na categoria.
WITH por_produto AS (
    SELECT
        pr.categoria,
        pr.produto,
        SUM(i.quantidade)                                         AS unidades,
        SUM(i.quantidade * i.preco_unitario)                      AS receita,
        SUM(i.quantidade * (i.preco_unitario - i.custo_unitario)) AS lucro_bruto
    FROM itens_venda AS i
    JOIN pedidos     AS p  ON p.pedido_id  = i.pedido_id
    JOIN produtos    AS pr ON pr.produto_id = i.produto_id
    WHERE p.status <> 'Cancelado'
    GROUP BY pr.categoria, pr.produto
)
SELECT
    RANK() OVER (ORDER BY lucro_bruto DESC)                        AS posicao_geral,
    RANK() OVER (PARTITION BY categoria ORDER BY lucro_bruto DESC) AS posicao_categoria,
    categoria,
    produto,
    unidades,
    ROUND(receita, 2)                                              AS receita,
    ROUND(lucro_bruto, 2)                                          AS lucro_bruto,
    ROUND(100.0 * lucro_bruto / receita, 1)                        AS margem_pct
FROM por_produto
ORDER BY posicao_geral;
