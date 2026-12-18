# Análises em SQL

Onze consultas em SQL (SQLite) sobre três bases que já uso nos meus dashboards: as vendas da loja **Nexo Eletrônicos**, o quadro de pessoal do projeto de **People Analytics** e os **632 mil acidentes** das rodovias federais registrados pela PRF de 2017 a 2025.

Cada consulta responde a uma pergunta de negócio e fica em um arquivo `.sql` comentado. O resultado de cada uma está salvo em [`resultados/`](resultados).

## O que as consultas usam

- `JOIN`, `LEFT JOIN` e `CROSS JOIN` entre tabelas de fatos e de dimensão
- CTEs (`WITH`), inclusive recursiva, para gerar a série de anos
- Funções de janela: `RANK`, `LAG`, `SUM`/`AVG ... OVER`, `PARTITION BY` e janela nomeada (`WINDOW`)
- Agregação condicional (`SUM(CASE ...)`) para pivotar categorias em colunas
- `GROUP BY` com `HAVING`, `COALESCE`, `NULLIF` e datas com `date()` e `julianday()`

## As consultas

| # | Base | Pergunta | Técnicas |
|---|---|---|---|
| [01](sql/01_resultado_mensal.sql) | Nexo | A loja dá lucro todo mês? | 3 CTEs, `LEFT JOIN`, DRE simplificada |
| [02](sql/02_ranking_produtos.sql) | Nexo | Quais produtos dão mais lucro, no geral e na categoria? | `RANK()` com e sem `PARTITION BY` |
| [03](sql/03_curva_abc.sql) | Nexo | Quais produtos formam 80% da receita? | Soma acumulada com janela, curva ABC |
| [04](sql/04_entregas_por_transportadora.sql) | Nexo | Qual transportadora entrega no prazo? | Agregação condicional, `julianday()` |
| [05](sql/05_reposicao_estoque.sql) | Nexo | O que precisa de reposição e por quantos dias o estoque dura? | `date()`, `CROSS JOIN`, `CASE` |
| [06](sql/06_turnover_anual.sql) | RH | Qual departamento perde mais gente por ano? | CTE recursiva, headcount médio |
| [07](sql/07_absenteismo.sql) | RH | Onde as ausências pesam mais, e de que tipo são? | Pivot com `SUM(CASE ...)` |
| [08](sql/08_salarios_por_nivel.sql) | RH | Como o salário de cada nível se compara à média do departamento? | Média ponderada em janela, `WINDOW` |
| [09](sql/09_mortes_por_tipo_de_dia.sql) | PRF | Feriadão mata mais que fim de semana? | `LEFT JOIN` com calendário, média por dia |
| [10](sql/10_trechos_mais_letais.sql) | PRF | Quais rodovias concentram mais mortes? | `HAVING`, `RANK()`, participação na UF |
| [11](sql/11_variacao_anual.sql) | PRF | As mortes estão caindo ou subindo? | `LAG()`, variação ano a ano |

## Alguns achados

- **Fim de semana mata mais que feriadão.** São 21,4 mortes por dia em fins de semana, 18,3 em feriados prolongados e 13,1 em dias úteis ([09](resultados/09_mortes_por_tipo_de_dia.md)).
- **A BR-101 na Bahia é a mais letal por acidente:** 16,5 mortes a cada 100 acidentes, mais que o dobro da BR-381 em Minas, que lidera em número absoluto ([10](resultados/10_trechos_mais_letais.md)).
- **As mortes voltaram a subir.** Depois de cair 15,6% em 2018, chegaram a 6.163 em 2024, o maior número desde 2017 ([11](resultados/11_variacao_anual.md)).
- **A Nexo fecha meses no prejuízo.** Janeiro e fevereiro de 2026 tiveram margem líquida negativa, porque as despesas fixas não acompanham a queda das vendas ([01](resultados/01_resultado_mensal.md)).
- **Três produtos estão no estoque mínimo ou abaixo dele**, entre eles o segundo produto que mais dá lucro ([05](resultados/05_reposicao_estoque.md)).

## Como rodar

Precisa só do Python 3 (o `sqlite3` já vem com ele).

```bash
python executar.py        # monta analises.db a partir de dados/ e roda as 11 consultas
python executar.py 09     # roda só a consulta 09
```

O banco também abre em qualquer cliente SQLite (DB Browser for SQLite, DBeaver, extensão SQLite do VS Code) para rodar as consultas uma a uma.

## Dados

| Tabela | Linhas | Origem |
|---|---|---|
| `acidentes` | 632.713 | Polícia Rodoviária Federal, dados abertos 2017–2025 (tratados em Python) |
| `calendario` | 3.287 | Calendário com feriados nacionais fixos e móveis, calculado em Python |
| `pedidos`, `itens_venda`, `produtos`, `despesas` | 1.381 pedidos | Base da loja [Nexo Eletrônicos](https://github.com/Naturo777/loja-eletronicos) |
| `funcionarios`, `ausencias` | 2.129 pessoas | Empresa fictícia, dados sintéticos gerados em Python |

Os mesmos dados alimentam os relatórios em [Power BI](https://github.com/Naturo777/dashboards-power-bi).

Autor: Marcelo Falcão · [portfólio](https://naturo777.github.io/portfolio/) · [github.com/Naturo777](https://github.com/Naturo777)
