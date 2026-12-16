P = []
def pagina(caminho, tipo, titulo, descricao, tags, corpo):
    P.append(dict(caminho=caminho, tipo=tipo, titulo=titulo, descricao=descricao, tags=tags, corpo=corpo.strip() + "\n"))

# ======================= LABORATÓRIOS =======================
pagina("laboratorios/lab-1-rls.md", "Laboratório", "Laboratório 1: Row Level Security no Supabase",
 "Controle de acesso por linha no PostgreSQL do Supabase, aplicado ao LF Joias.", ["rls", "supabase", "seguranca"], """
O laboratório leva para o banco a regra de que cada cliente só acessa os próprios pedidos e ordens de serviço, enquanto o administrador da loja acessa tudo (regras 6 e 7 do minimundo).[^minimundo]

# Conceitos

- [Row Level Security](../conceitos/row-level-security.md): o filtro por linha aplicado pelo próprio PostgreSQL.
- [USING e WITH CHECK](../conceitos/using-e-with-check.md): qual linha o comando alcança e qual linha pode ser gravada.
- [SECURITY DEFINER](../conceitos/security-definer.md): funções auxiliares que as políticas usam.
- [GRANT e RLS](../conceitos/grant-e-rls.md): permissão na tabela e filtro nas linhas.
- [Testar RLS trocando de role](../conceitos/testar-rls-trocando-de-role.md): por que o teste não pode rodar como dono da tabela.

# O que foi feito no LF Joias

1. Primeira versão: uma política `FOR ALL` por tabela, com a fórmula "é admin ou é dono".[^sql-rls-v1]
2. Revisão: políticas separadas por comando. O cliente só lê os próprios pedidos e compra pela função [registrar_venda](../funcoes/registrar_venda.md); abre ordem de serviço apenas como solicitação; o catálogo passou a exigir login.[^sql-rls-v2]
3. Testes automáticos que entram como visitante, dois clientes e administrador.[^sql-testes]

As tabelas protegidas estão em [tabelas](../tabelas/index.md).

# Resultado

- Projeto Supabase, 2026-12-16: 46 de 46 testes OK.[^res-supabase]
- Os mesmos testes contra a primeira versão: 38 de 46, com 8 falhas.[^res-antigas] Veja [o que os testes acharam](../consultas/o-que-os-testes-acharam-na-primeira-versao.md).

Como repetir: [rodar os testes de RLS](../playbooks/rodar-testes-rls.md).
""")

pagina("laboratorios/lab-2-mongodb.md", "Laboratório", "Laboratório 2: modelo de documentos no MongoDB",
 "O mesmo domínio da joalheria modelado para MongoDB pelas consultas, com validação e venda atômica.", ["mongodb", "modelagem"], """
O laboratório remodela o LF Joias para documentos: em vez de seguir as entidades, a modelagem segue o que é lido junto.[^mongo-colecoes]

# Conceitos

- [Embutir ou referenciar](../conceitos/embutir-ou-referenciar.md)
- [Compensação](../conceitos/compensacao.md): a venda de vários itens sem transação.
- [Bloqueio otimista](../conceitos/bloqueio-otimista.md), na versão para documentos.

# O que foi feito no LF Joias

- Cinco coleções no lugar de seis tabelas: [clientes](../colecoes/clientes.md), [produtos](../colecoes/produtos.md), [servicos](../colecoes/servicos.md), [pedidos](../colecoes/pedidos.md) e [ordens_servico](../colecoes/ordens_servico.md).[^mongo-colecoes]
- Validação com `$jsonSchema` e índice único de CPF.[^mongo-colecoes]
- Os mesmos cenários de dados do script SQL.[^mongo-dados]
- Venda com baixa atômica por documento e compensação; OS com versão.[^mongo-operacoes]

# Resultado

Num MongoDB 7: 13 de 13 testes OK.[^res-mongo] Comparação com o relacional em [relacional ou documentos](../consultas/relacional-ou-documentos.md).

Como repetir: [rodar os testes do MongoDB](../playbooks/rodar-testes-mongo.md).
""")

pagina("laboratorios/lab-3-cache-aside.md", "Laboratório", "Laboratório 3: cache-aside com Redis",
 "API Spring Boot que guarda o catálogo no Redis e nunca guarda dados pessoais.", ["cache", "redis", "api"], """
O laboratório coloca um cache entre os clientes e o banco. A [API do catálogo](../api/api-do-catalogo.md) consulta o Redis antes do Supabase e apaga as cópias quando o dado muda.[^api-catalogo]

# Conceitos

- [Cache-aside](../conceitos/cache-aside.md)
- [Invalidação de cache](../conceitos/invalidacao-de-cache.md)
- [CAP](../conceitos/cap.md): por que o catálogo tolera atraso e a venda não.

# Decisões no LF Joias

- Só o catálogo (produtos e serviços) entra no cache; pedidos e ordens de serviço nunca, porque o Redis não aplica o RLS.[^api-catalogo]
- O token do usuário é conferido antes de olhar o cache.[^api-seguranca]
- A API chama o Supabase com o token do usuário, então o RLS continua valendo.[^api-supabase]
- Se o Redis falhar, a leitura vira MISS e a API segue pelo banco.[^api-redis]

# Resultado

`mvn test`: 13 testes, nenhuma falha.[^res-api-testes] Numa execução com Redis real e uma imitação do Supabase, a sequência foi 401 sem token, MISS, HIT, INVALIDADO, MISS, e a API continuou respondendo com o Redis desligado.[^res-api-execucao]

Como repetir: [rodar a API](../playbooks/rodar-api.md). Pergunta frequente: [por que pedidos não entram no cache](../consultas/por-que-pedidos-nao-entram-no-cache.md).
""")

pagina("laboratorios/lab-4-object-storage.md", "Laboratório", "Laboratório 4: object storage no Supabase",
 "Fotos de produtos e de peças da banca em buckets privados, com o caminho guardado no banco.", ["storage", "supabase"], """
O laboratório tira os arquivos binários do banco: as fotos vão para buckets do Supabase Storage e o PostgreSQL guarda só o caminho.[^sql-storage]

# Conceitos

- [Object storage](../conceitos/object-storage.md)

# O que foi feito no LF Joias

- Buckets privados [produtos](../storage/produtos.md) e [os-fotos](../storage/os-fotos.md).[^sql-storage]
- Tabelas [ProdutoImagem](../tabelas/produtoimagem.md) e [OSImagem](../tabelas/osimagem.md), com RLS e um `CHECK` que exige o arquivo na pasta do próprio produto ou OS.[^sql-storage]
- Função [id_da_pasta](../funcoes/id_da_pasta.md), usada nas políticas de `storage.objects`.[^sql-storage]

# Resultado

Os testes 40 a 46 cobrem o Storage e passaram no projeto Supabase.[^res-supabase]
""")

pagina("laboratorios/lab-5-acid-cap.md", "Laboratório", "Laboratório 5: ACID, CAP e bloqueio otimista",
 "Venda com baixa de estoque numa transação e ordem de serviço protegida contra atualização perdida.", ["transacoes", "concorrencia"], """
O laboratório trata de transações e concorrência no LF Joias. A regra 2 do minimundo diz que a venda reduz o estoque disponível.[^minimundo] O script 04 implementa isso numa transação e acrescenta versão às ordens de serviço.[^sql-transacoes]

# Conceitos

- [ACID](../conceitos/acid.md)
- [Bloqueio otimista](../conceitos/bloqueio-otimista.md)
- [CAP](../conceitos/cap.md)

# O que foi feito no LF Joias

- [registrar_venda](../funcoes/registrar_venda.md): pedido, itens e baixa de estoque juntos.[^sql-transacoes]
- [cancelar_pedido](../funcoes/cancelar_pedido.md): devolve o estoque, só para o administrador.[^sql-transacoes]
- Coluna `versao` em [Produto](../tabelas/produto.md) e [OrdemServico](../tabelas/ordemservico.md), somada pelo gatilho [incrementar_versao](../funcoes/incrementar_versao.md).[^sql-transacoes]
- [atualizar_os](../funcoes/atualizar_os.md): só grava com a versão lida; senão, conflito.[^sql-transacoes]

# Resultado

Os testes 7 a 14, 31 a 34, 38 e 39 cobrem venda, versão e cancelamento, e passaram no projeto Supabase.[^res-supabase]
""")

pagina("laboratorios/lab-6-llm-wiki.md", "Laboratório", "Laboratório 6: LLM Wiki",
 "Esta wiki: conhecimento dos laboratórios mantido por um LLM no padrão OKF.", ["llm-wiki", "okf"], """
O laboratório pede uma base de conhecimento escrita e mantida por um LLM, na ideia de Andrej Karpathy, no formato Open Knowledge Format.[^karpathy][^okf]

# Conceitos

- [LLM Wiki](../conceitos/llm-wiki.md)
- [Open Knowledge Format](../conceitos/okf.md)

# Como esta wiki aplica a ideia

- **Fontes brutas** em `raw/`: cópias dos scripts, códigos, documentos e resultados de teste. O LLM lê e não altera.[^karpathy]
- **Páginas** como esta: escritas pelo LLM, ligadas entre si, cada afirmação com nota de rodapé para a fonte.[^okf]
- **Esquema** em `AGENTS.md`: regras de formato e as operações de ingestão, consulta e verificação.[^karpathy]
- `index.md` em cada pasta e `log.md` na raiz.[^okf]

A verificação usa o validador oficial do OKF e checagens próprias (páginas órfãs, notas sem fonte, tabelas sem página). As [consultas](../consultas/index.md) são respostas arquivadas de volta na wiki, como o padrão sugere.[^karpathy]
""")
