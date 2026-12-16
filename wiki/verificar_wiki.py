"""
Verificação da estrutura da wiki do LF Joias (laboratório 6).

Confere, para cada página em wiki/:
  - metadados YAML com titulo, tipo, fontes e processo;
  - todo arquivo listado em "fontes" existe no repositório;
  - todo link relativo para outra página aponta para um arquivo que existe;
  - toda nota de rodapé usada tem definição, e toda definição é usada;
  - toda nota de rodapé cita um arquivo do repositório que existe;
  - toda página está ligada a partir do índice (wiki/index.md).
E, para o projeto:
  - toda tabela criada nos scripts sql/ tem uma página em wiki/tabelas/.

NÃO confere se o texto está correto. Isso é trabalho de revisão humana.

Uso (na raiz do repositório):  python wiki/verificar_wiki.py
Sai com código 1 se encontrar algum problema.
"""
import re
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
WIKI = RAIZ / "wiki"
CAMPOS = ("titulo", "tipo", "fontes", "processo")

LINK = re.compile(r"\[[^\]]*\]\(([^)#\s]+\.md)(?:#[^)]*)?\)")
NOTA_USO = re.compile(r"\[\^([\w-]+)\](?!:)")
NOTA_DEF = re.compile(r"^\[\^([\w-]+)\]:\s*(.+)$", re.MULTILINE)
CODIGO = re.compile(r"`([^`]+)`")
TABELA_SQL = re.compile(r"CREATE TABLE (?:IF NOT EXISTS )?(\w+)", re.IGNORECASE)


def metadados(texto):
    if not texto.startswith("---\n"):
        return None
    fim = texto.find("\n---", 4)
    if fim < 0:
        return None
    dados = {}
    for linha in texto[4:fim].splitlines():
        if ":" in linha:
            chave, valor = linha.split(":", 1)
            dados[chave.strip()] = valor.strip()
    return dados


def verificar():
    problemas = []
    paginas = sorted(p for p in WIKI.rglob("*.md"))
    ligadas = set()

    for pagina in paginas:
        nome = pagina.relative_to(RAIZ).as_posix()
        texto = pagina.read_text(encoding="utf-8")

        meta = metadados(texto)
        if meta is None:
            problemas.append(f"{nome}: sem metadados YAML no início")
            meta = {}
        for campo in CAMPOS:
            if campo not in meta:
                problemas.append(f"{nome}: metadado '{campo}' ausente")
        for fonte in re.findall(r"[^\[\],\s]+", meta.get("fontes", "")):
            if not (RAIZ / fonte).exists():
                problemas.append(f"{nome}: fonte inexistente {fonte}")

        # exemplos dentro de `código` não contam como links nem notas
        sem_codigo = re.sub(r"`[^`\n]*`", "", NOTA_DEF.sub("", texto))
        for alvo in LINK.findall(sem_codigo):
            if alvo.startswith(("http://", "https://")):
                continue
            destino = (pagina.parent / alvo).resolve()
            if not destino.exists():
                problemas.append(f"{nome}: link quebrado para {alvo}")
            elif pagina.name == "index.md":
                ligadas.add(destino)

        usadas = set(NOTA_USO.findall(sem_codigo))
        definidas = dict(NOTA_DEF.findall(texto))
        for nota in usadas - definidas.keys():
            problemas.append(f"{nome}: nota [^{nota}] usada sem definição")
        for nota in definidas.keys() - usadas:
            problemas.append(f"{nome}: nota [^{nota}] definida e não usada")
        for nota, conteudo in definidas.items():
            arquivos = CODIGO.findall(conteudo)
            if not arquivos:
                problemas.append(f"{nome}: nota [^{nota}] não cita arquivo")
            for arquivo in arquivos:
                if not (RAIZ / arquivo).exists():
                    problemas.append(f"{nome}: nota [^{nota}] cita arquivo inexistente {arquivo}")

    indice = (WIKI / "index.md").resolve()
    for pagina in paginas:
        if pagina.resolve() != indice and pagina.resolve() not in ligadas:
            problemas.append(f"{pagina.relative_to(RAIZ).as_posix()}: não está ligada no índice")

    for script in sorted((RAIZ / "sql").glob("*.sql")):
        for tabela in TABELA_SQL.findall(script.read_text(encoding="utf-8")):
            if not (WIKI / "tabelas" / f"{tabela.lower()}.md").exists():
                problemas.append(f"tabela {tabela} ({script.name}) sem página em wiki/tabelas/")

    return paginas, problemas


if __name__ == "__main__":
    paginas, problemas = verificar()
    for p in problemas:
        print("PROBLEMA:", p)
    print(f"{len(paginas)} páginas verificadas, {len(problemas)} problema(s).")
    sys.exit(1 if problemas else 0)
