"""Gera o bundle OKF lf-joias-llm-wiki a partir das paginas escritas e do catalogo do banco."""
import json, os, re, subprocess, sys
sys.path.insert(0, os.path.dirname(__file__))
from fontes import FONTES
import paginas_labs, paginas_conceitos, paginas_entidades  # noqa: registram paginas
from paginas_labs import P, pagina

RAIZ = sys.argv[1]
ATOR = "claude/claude-opus-5-5"
AGORA = sys.argv[2]  # RFC 3339 UTC

def q(sql):
    r = subprocess.run(["psql", "-h", "/tmp", "-p", "5433", "-U", "postgres", "-d", "lf", "-At", "-F", "\t", "-c", sql],
                       capture_output=True, text=True, check=True)
    return [l.split("\t") for l in r.stdout.strip("\n").splitlines() if l]

# ----------------------------------------------------------- scripts que tocam cada objeto
SCRIPTS = {k: v for k, v in FONTES.items() if k.startswith("sql-") and k != "sql-testes"}
def scripts_com(padrao):
    ach = []
    for sid, (res, _) in SCRIPTS.items():
        texto = open(os.path.join(RAIZ, res.lstrip("/")), encoding="utf-8").read()
        if re.search(padrao, texto, re.IGNORECASE):
            ach.append(sid)
    return ach

# ----------------------------------------------------------- páginas de tabelas (catálogo)
TABELAS = {
 "cliente": ("Cliente", "Cadastro único de clientes por CPF, usado no varejo e na banca."),
 "produto": ("Produto", "Peças prontas à venda no varejo, com estoque e versão."),
 "catalogoservico": ("CatalogoServico", "Serviços padronizados da banca, com preço de referência e prazo."),
 "pedidovenda": ("PedidoVenda", "Cabeçalho de uma compra de produtos por um cliente."),
 "itenspedido": ("ItensPedido", "Cada produto, quantidade e preço dentro de um pedido de venda."),
 "ordemservico": ("OrdemServico", "Conserto (Reparo) ou fabricação (Encomenda) de uma peça na banca."),
 "administrador": ("Administrador", "UUIDs dos usuários da loja com acesso total; sem política de RLS."),
 "produtoimagem": ("ProdutoImagem", "Caminho, no bucket produtos, de cada foto de produto."),
 "osimagem": ("OSImagem", "Caminho, no bucket os-fotos, de cada foto da peça recebida na banca."),
}
RELACIONADAS = {
 "cliente": "[Row Level Security](../conceitos/row-level-security.md), [clientes no MongoDB](../colecoes/clientes.md)",
 "produto": "[ACID](../conceitos/acid.md), [cache-aside](../conceitos/cache-aside.md), [produtos no MongoDB](../colecoes/produtos.md)",
 "catalogoservico": "[cache-aside](../conceitos/cache-aside.md), [servicos no MongoDB](../colecoes/servicos.md)",
 "pedidovenda": "[registrar_venda](../funcoes/registrar_venda.md), [pedidos no MongoDB](../colecoes/pedidos.md)",
 "itenspedido": "[is_owner_pedido](../funcoes/is_owner_pedido.md), [pedidos no MongoDB](../colecoes/pedidos.md)",
 "ordemservico": "[USING e WITH CHECK](../conceitos/using-e-with-check.md), [atualizar_os](../funcoes/atualizar_os.md), [ordens_servico no MongoDB](../colecoes/ordens_servico.md)",
 "administrador": "[is_admin](../funcoes/is_admin.md), [Row Level Security](../conceitos/row-level-security.md)",
 "produtoimagem": "[bucket produtos](../storage/produtos.md), [object storage](../conceitos/object-storage.md)",
 "osimagem": "[bucket os-fotos](../storage/os-fotos.md), [object storage](../conceitos/object-storage.md)",
}
for t, (nome, desc) in TABELAS.items():
    cols = q(f"""select a.attname, format_type(a.atttypid,a.atttypmod), case when a.attnotnull then 'sim' else 'não' end,
                 coalesce(pg_get_expr(d.adbin,d.adrelid),'') from pg_attribute a
                 left join pg_attrdef d on d.adrelid=a.attrelid and d.adnum=a.attnum
                 where a.attrelid='public.{t}'::regclass and a.attnum>0 and not a.attisdropped order by a.attnum""")
    cons = q(f"select conname, pg_get_constraintdef(oid) from pg_constraint where conrelid='public.{t}'::regclass order by contype desc, conname")
    pols = q(f"select policyname, cmd, array_to_string(roles,','), coalesce(qual,''), coalesce(with_check,'') from pg_policies where schemaname='public' and tablename='{t}' order by policyname")
    criacao = scripts_com(rf"CREATE TABLE (IF NOT EXISTS )?{nome}\b")
    alteracao = [s for s in scripts_com(rf"ALTER TABLE\s+{nome}\b") if s not in criacao]
    pol_src = sorted(set(s for p in pols for s in scripts_com(rf'CREATE POLICY "{p[0]}"')))
    linhas = [f"{desc}[^{criacao[0]}]", ""]
    if alteracao:
        linhas += ["Alterações posteriores (RLS, colunas ou restrições): " + ", ".join(f"[^{s}]" for s in alteracao).replace(", ", " "), ""]
    linhas += ["# Schema", "", "| Coluna | Tipo | Obrigatória | Padrão |", "|---|---|---|---|"]
    for n, ty, nn, df in [(c + ["", ""])[:4] for c in cols]:
        linhas.append(f"| `{n}` | {ty} | {nn} | {('`' + df + '`') if df else ''} |")
    linhas += ["", "# Restrições", ""]
    for n, dfn in cons:
        linhas.append(f"- `{n}`: `{dfn}`")
    linhas += ["", "# Políticas de RLS", ""]
    if not pols:
        linhas.append("Nenhuma política. Com RLS ligado e sem política, vale a negação padrão: nenhum usuário da API lê ou altera a tabela." + "".join(f"[^{s}]" for s in scripts_com(r"ALTER TABLE Administrador\s+ENABLE ROW LEVEL SECURITY")))
    else:
        linhas += ["| Política | Comando | Para | USING | WITH CHECK |", "|---|---|---|---|---|"]
        for n, cmd, roles, qu, wc in [(p + ["", ""])[:5] for p in pols]:
            linhas.append(f"| `{n}` | {cmd} | {roles} | {('`' + qu + '`') if qu else ''} | {('`' + wc + '`') if wc else ''} |")
        linhas += ["", "Políticas criadas em: " + " ".join(f"[^{s}]" for s in pol_src)]
    linhas += ["", f"Relacionadas: {RELACIONADAS[t]}."]
    pagina(f"tabelas/{t}.md", "Tabela PostgreSQL", nome, desc, ["postgresql", "tabela"], "\n".join(linhas))

# ----------------------------------------------------------- páginas de funções (catálogo)
FUNCOES = {
 "is_admin": ("O usuário logado está na tabela Administrador?", "sql-rls-v1", "Usada por quase todas as políticas; ver [Row Level Security](../conceitos/row-level-security.md)."),
 "is_owner_cliente": ("O cliente informado pertence ao usuário logado?", "sql-rls-v1", "Usada pelas políticas de [PedidoVenda](../tabelas/pedidovenda.md) e [OrdemServico](../tabelas/ordemservico.md)."),
 "is_owner_pedido": ("O pedido informado pertence, via cliente, ao usuário logado?", "sql-rls-v1", "Existe porque [ItensPedido](../tabelas/itenspedido.md) não tem a coluna do cliente."),
 "is_owner_os": ("A ordem de serviço informada pertence ao usuário logado?", "sql-rls-v2", "Usada pela política de leitura do [bucket os-fotos](../storage/os-fotos.md) e por [OSImagem](../tabelas/osimagem.md)."),
 "registrar_venda": ("Cria pedido e itens e baixa o estoque numa transação, com o preço do banco.", "sql-transacoes", "Ver [ACID](../conceitos/acid.md); testes 7 a 14 no projeto Supabase.[^res-supabase]"),
 "cancelar_pedido": ("Só para o administrador: devolve o estoque e marca o pedido como Cancelado.", "sql-transacoes", "Testes 38 e 39 no projeto Supabase.[^res-supabase]"),
 "atualizar_os": ("Atualiza uma OS só se a versão lida ainda for a do banco; senão, erro de conflito.", "sql-transacoes", "Ver [bloqueio otimista](../conceitos/bloqueio-otimista.md); testes 31 a 34.[^res-supabase]"),
 "incrementar_versao": ("Gatilho que soma 1 na coluna versao a cada UPDATE.", "sql-transacoes", "Ligado a [Produto](../tabelas/produto.md) e [OrdemServico](../tabelas/ordemservico.md)."),
 "id_da_pasta": ("Lê o número da pasta de um caminho de arquivo; devolve NULL se não for número.", "sql-storage", "Usada nos `CHECK` de [ProdutoImagem](../tabelas/produtoimagem.md) e [OSImagem](../tabelas/osimagem.md) e nas políticas do Storage."),
}
for f, (desc, src, uso) in FUNCOES.items():
    d = json.loads(q(f"select json_build_object('def', pg_get_functiondef(p.oid), 'seg', case when p.prosecdef then 'SECURITY DEFINER' else 'SECURITY INVOKER' end) from pg_proc p join pg_namespace n on n.oid=p.pronamespace where n.nspname='public' and p.proname='{f}'")[0][0])
    definicao, seg = d["def"], d["seg"]
    corpo = f"{desc}[^{src}]\n\nSegurança: `{seg}`.\n\n# Definição\n\n```sql\n{definicao.strip()}\n```\n\n{uso}\n"
    pagina(f"funcoes/{f}.md", "Função PostgreSQL", f, desc, ["postgresql", "funcao"], corpo)

# ----------------------------------------------------------- escrita dos conceitos
FOOT = re.compile(r"\[\^([\w-]+)\](?!:)")
def yq(s):  # string YAML segura (JSON é YAML válido)
    return json.dumps(s, ensure_ascii=False)

for p in P:
    usados = list(dict.fromkeys(FOOT.findall(p["corpo"])))
    faltando = [u for u in usados if u not in FONTES]
    if faltando:
        raise SystemExit(f"{p['caminho']}: fonte sem registro {faltando}")
    fm = ["---", f"type: {yq(p['tipo'])}", f"title: {yq(p['titulo'])}", f"description: {yq(p['descricao'])}",
          "tags: [" + ", ".join(yq(t) for t in p["tags"]) + "]",
          f'generated: {{ by: "{ATOR}", at: "{AGORA}" }}', "sources:"]
    for u in usados:
        res, tit = FONTES[u]
        fm += [f"  - id: {u}", f"    resource: {yq(res)}", f"    title: {yq(tit)}"]
    fm.append("---")
    notas = "\n".join(f"[^{u}]: {FONTES[u][1]}" for u in usados)
    texto = "\n".join(fm) + "\n\n" + p["corpo"].rstrip() + "\n\n" + notas + "\n"
    destino = os.path.join(RAIZ, p["caminho"])
    os.makedirs(os.path.dirname(destino), exist_ok=True)
    open(destino, "w", encoding="utf-8").write(texto)

# ----------------------------------------------------------- índices por pasta
PASTAS = [
 ("laboratorios", "Laboratórios", "Um por laboratório da disciplina: objetivo, o que foi feito e resultado."),
 ("conceitos", "Conceitos", "O conhecimento tratado nos laboratórios, com fontes."),
 ("dominio", "Domínio", "O negócio da LF Joias e suas regras."),
 ("tabelas", "Tabelas PostgreSQL", "Esquema, restrições e políticas, gerados do catálogo do banco."),
 ("funcoes", "Funções PostgreSQL", "Definições das funções, geradas do catálogo do banco."),
 ("colecoes", "Coleções MongoDB", "O modelo de documentos do laboratório 2."),
 ("storage", "Buckets de Storage", "Os buckets do laboratório 4 e suas políticas."),
 ("api", "API", "A API do laboratório 3."),
 ("playbooks", "Playbooks", "Como repetir os testes e demonstrações."),
 ("consultas", "Consultas", "Perguntas respondidas a partir da wiki e arquivadas como páginas."),
]
for pasta, titulo, _ in PASTAS:
    itens = sorted([p for p in P if p["caminho"].startswith(pasta + "/")], key=lambda p: p["caminho"])
    linhas = [f"# {titulo}", ""] + [f"* [{p['titulo']}]({os.path.basename(p['caminho'])}) - {p['descricao']}" for p in itens]
    open(os.path.join(RAIZ, pasta, "index.md"), "w", encoding="utf-8").write("\n".join(linhas) + "\n")

raiz = ["---", 'okf_version: "0.3"', 'title: "LLM Wiki dos laboratórios de Banco de Dados 2 (LF Joias)"',
        'description: "Conhecimento dos seis laboratórios de BD2 (RLS, MongoDB, cache-aside, object storage, ACID e CAP, LLM Wiki) aplicado ao projeto LF Joias; use para estudar os conceitos e localizar onde cada um está implementado."',
        "---", "", "# LLM Wiki dos laboratórios de Banco de Dados 2", "",
        "Autor do projeto: Lenildo Rodrigues Pessoa Filho (IFPB, Análise e Desenvolvimento de Sistemas).", "",
        "Páginas escritas e mantidas por um LLM a partir das fontes em `raw/`, seguindo as regras de `AGENTS.md`.", ""]
raiz += ["# Por onde começar", "",
         "* [Laboratório 1: Row Level Security](laboratorios/lab-1-rls.md) - controle de acesso por linha no Supabase",
         "* [LF Joias](dominio/lf-joias.md) - o domínio usado em todos os laboratórios",
         "* [LLM Wiki](conceitos/llm-wiki.md) - como esta wiki funciona", "", "# Seções", ""]
raiz += [f"* [{t}]({p}/) - {d}" for p, t, d in PASTAS]
raiz += ["", "# Registro", "", "* [Registro de alterações](log.md) - ingestões, consultas e verificações, da mais recente para a mais antiga"]
open(os.path.join(RAIZ, "index.md"), "w", encoding="utf-8").write("\n".join(raiz) + "\n")
print("paginas:", len(P))
