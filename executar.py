"""Monta o banco SQLite a partir dos CSVs e roda todas as consultas da pasta sql/.

Uso:
    python executar.py            # monta o banco e roda tudo
    python executar.py 03         # roda só as consultas cujo nome começa com 03

Os resultados vão para resultados/<consulta>.md (tabelas em Markdown).
Só usa a biblioteca padrão do Python (sqlite3, csv, gzip).
"""
import csv
import gzip
import sqlite3
import sys
from pathlib import Path

RAIZ = Path(__file__).parent
DADOS = RAIZ / "dados"
BANCO = RAIZ / "analises.db"

# tabela -> (arquivo, colunas numéricas inteiras, colunas numéricas decimais)
TABELAS = {
    "produtos": ("produtos.csv", {"produto_id", "estoque_atual", "estoque_minimo"}, {"preco_custo", "preco_venda"}),
    "pedidos": ("pedidos.csv", {"pedido_id"}, {"frete", "custo_frete"}),
    "itens_venda": ("itens_venda.csv", {"item_id", "pedido_id", "produto_id", "quantidade"}, {"preco_unitario", "custo_unitario"}),
    "despesas": ("despesas.csv", set(), {"valor"}),
    "funcionarios": ("funcionarios.csv", {"avaliacao"}, {"salario"}),
    "ausencias": ("ausencias.csv", {"dias"}, set()),
    "calendario": ("calendario_feriados.csv", set(), set()),
    "acidentes": ("acidentes.csv.gz", {"id", "hora", "br", "pessoas", "mortos", "feridos_graves", "feridos_leves", "veiculos"}, set()),
}


def abrir(caminho: Path):
    if caminho.suffix == ".gz":
        return gzip.open(caminho, "rt", encoding="utf-8", newline="")
    return open(caminho, encoding="utf-8", newline="")


def converter(valor, coluna, inteiros, decimais):
    if valor == "":
        return None
    if coluna in inteiros:
        return int(float(valor))
    if coluna in decimais:
        return float(valor)
    return valor


def montar_banco():
    BANCO.unlink(missing_ok=True)
    con = sqlite3.connect(BANCO)
    for tabela, (arquivo, inteiros, decimais) in TABELAS.items():
        with abrir(DADOS / arquivo) as f:
            leitor = csv.reader(f)
            colunas = next(leitor)
            tipos = ["INTEGER" if c in inteiros else "REAL" if c in decimais else "TEXT" for c in colunas]
            con.execute(f"CREATE TABLE {tabela} ({', '.join(f'{c} {t}' for c, t in zip(colunas, tipos))})")
            marcadores = ", ".join("?" * len(colunas))
            linhas = ([converter(v, c, inteiros, decimais) for v, c in zip(linha, colunas)] for linha in leitor)
            con.executemany(f"INSERT INTO {tabela} VALUES ({marcadores})", linhas)
        total = con.execute(f"SELECT COUNT(*) FROM {tabela}").fetchone()[0]
        print(f"  {tabela:<13} {total:>8,} linhas".replace(",", "."))
    # índices para as junções e filtros mais usados
    con.executescript("""
        CREATE INDEX ix_itens_pedido ON itens_venda (pedido_id);
        CREATE INDEX ix_itens_produto ON itens_venda (produto_id);
        CREATE INDEX ix_acidentes_data ON acidentes (data);
        CREATE INDEX ix_ausencias_matricula ON ausencias (matricula);
    """)
    con.commit()
    return con


def formatar(valor):
    if valor is None:
        return ""
    if isinstance(valor, float):
        return f"{valor:,}".replace(",", "X").replace(".", ",").replace("X", ".")
    if isinstance(valor, int):
        return f"{valor:,}".replace(",", ".")
    return str(valor)


def rodar(con, arquivo: Path):
    sql = arquivo.read_text(encoding="utf-8")
    cursor = con.execute(sql)
    colunas = [d[0] for d in cursor.description]
    linhas = cursor.fetchall()
    titulo = sql.splitlines()[0].lstrip("- ").strip()
    md = [f"# {titulo}", "", f"Consulta: [`sql/{arquivo.name}`](../sql/{arquivo.name})", "",
          "| " + " | ".join(colunas) + " |", "|" + "---|" * len(colunas)]
    md += ["| " + " | ".join(formatar(v) for v in linha) + " |" for linha in linhas]
    (RAIZ / "resultados" / f"{arquivo.stem}.md").write_text("\n".join(md) + "\n", encoding="utf-8")
    print(f"  {arquivo.name:<40} {len(linhas):>4} linhas")


if __name__ == "__main__":
    filtro = sys.argv[1] if len(sys.argv) > 1 else ""
    print("Montando o banco:")
    con = montar_banco()
    print("Rodando as consultas:")
    for arquivo in sorted((RAIZ / "sql").glob(f"{filtro}*.sql")):
        rodar(con, arquivo)
    con.close()
