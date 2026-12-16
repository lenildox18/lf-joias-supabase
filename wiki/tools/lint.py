"""Verificação (lint) da LLM Wiki do LF Joias.

1. Roda o validador oficial do OKF v0.3 (tools/okf_validate.py) sobre o bundle.
2. Faz as checagens da LLM Wiki (operação "lint" de Karpathy):
   - toda nota de rodapé usada tem uma entrada em sources, e toda fonte é citada;
   - todo link relativo para .md aponta para um arquivo que existe;
   - toda página de conceito aparece no index.md da sua pasta;
   - nenhuma página é órfã (todas recebem link de outra página além do índice);
   - toda tabela criada nos scripts de raw/sql/ tem página em tabelas/;
   - nenhuma página traz verified (só uma pessoa pode registrar);
   - log.md tem uma entrada de hoje ou anterior, com a data mais recente primeiro.

Uso (na raiz do bundle):  python tools/lint.py
Sai com código 1 se houver erro do OKF ou problema da wiki.
"""
import os
import re
import subprocess
import sys
from pathlib import Path

import yaml

RAIZ = Path(__file__).resolve().parent.parent
RESERVADOS = {"index.md", "log.md"}
LINK = re.compile(r"\[[^\]]*\]\(([^)\s#]+)(?:#[^)]*)?\)")
NOTA_USO = re.compile(r"\[\^([\w-]+)\](?!:)")
NOTA_DEF = re.compile(r"^\[\^([\w-]+)\]:", re.MULTILINE)
TABELA_SQL = re.compile(r"CREATE TABLE (?:IF NOT EXISTS )?(\w+)", re.IGNORECASE)


def frontmatter(texto):
    if not texto.startswith("---\n"):
        return None, texto
    fim = texto.find("\n---", 4)
    return yaml.safe_load(texto[4:fim]), texto[fim + 4:]


def sem_codigo(texto):
    texto = re.sub(r"```.*?```", "", texto, flags=re.S)
    return re.sub(r"`[^`\n]*`", "", texto)


def conceitos():
    for p in sorted(RAIZ.rglob("*.md")):
        rel = p.relative_to(RAIZ)
        if rel.parts[0] in ("raw", "tools") or p.name in RESERVADOS or any(x.startswith(".") for x in rel.parts):
            continue
        fm, corpo = frontmatter(p.read_text(encoding="utf-8"))
        if fm and fm.get("type"):
            yield p, fm, corpo


def main():
    problemas = []

    # 1. validador oficial
    print("== Validador oficial OKF v0.3 ==")
    r = subprocess.run([sys.executable, str(RAIZ / "tools" / "okf_validate.py"), str(RAIZ)], capture_output=True, text=True)
    saida = r.stdout.strip()
    print(saida)
    erros_okf = r.returncode != 0
    # W120 (arquivo .md que não é conceito) só é esperado para a documentação e as fontes brutas
    def esperado(linha):
        return "W120" in linha and linha.startswith(("AGENTS.md:", "README.md:", "raw/"))
    nao_esperados = [l for l in saida.splitlines() if " warning " in l and not esperado(l)]
    for l in nao_esperados:
        problemas.append("OKF: " + l)

    # 2. checagens da LLM Wiki
    print("\n== Checagens da LLM Wiki ==")
    paginas = list(conceitos())
    recebem_link = {}
    for p, fm, corpo in paginas:
        nome = p.relative_to(RAIZ).as_posix()
        ids = {s.get("id") for s in (fm.get("sources") or [])}
        limpo = sem_codigo(corpo)
        usadas = set(NOTA_USO.findall(NOTA_DEF.sub("", limpo)))
        for n in usadas - ids:
            problemas.append(f"{nome}: nota [^{n}] sem fonte em sources")
        for n in ids - usadas:
            problemas.append(f"{nome}: fonte {n} listada e não citada")
        if "verified" in fm:
            problemas.append(f"{nome}: tem verified; só uma pessoa pode registrar")
        for alvo in LINK.findall(limpo):
            if alvo.startswith(("http://", "https://")):
                continue
            destino = (p.parent / alvo).resolve()
            if not destino.exists():
                problemas.append(f"{nome}: link quebrado para {alvo}")
            elif destino != p.resolve():
                recebem_link.setdefault(destino, set()).add(p.resolve())
        indice = p.parent / "index.md"
        if not indice.exists() or f"({p.name})" not in indice.read_text(encoding="utf-8"):
            problemas.append(f"{nome}: não está no index.md da pasta")

    for p, _, _ in paginas:
        if not recebem_link.get(p.resolve()):
            problemas.append(f"{p.relative_to(RAIZ).as_posix()}: página órfã (nenhuma outra página aponta para ela)")

    for script in sorted((RAIZ / "raw" / "sql").glob("*.sql")):
        for tabela in TABELA_SQL.findall(script.read_text(encoding="utf-8")):
            if not (RAIZ / "tabelas" / f"{tabela.lower()}.md").exists():
                problemas.append(f"tabela {tabela} ({script.name}) sem página em tabelas/")

    datas = re.findall(r"^## (\d{4}-\d{2}-\d{2})$", (RAIZ / "log.md").read_text(encoding="utf-8"), re.MULTILINE)
    if not datas:
        problemas.append("log.md sem entradas")
    elif datas != sorted(datas, reverse=True):
        problemas.append("log.md fora de ordem (a data mais recente vem primeiro)")

    for pr in problemas:
        print("PROBLEMA:", pr)
    print(f"{len(paginas)} páginas de conceito verificadas; {len(problemas)} problema(s) da wiki; "
          f"validador OKF: {'com erros' if erros_okf else 'sem erros'}.")
    return 1 if (problemas or erros_okf) else 0


if __name__ == "__main__":
    sys.exit(main())
