from paginas_labs import pagina, P

# ======================= DOMÍNIO =======================
pagina("dominio/lf-joias.md", "Domínio", "LF Joias",
 "Joalheria com venda no varejo e serviços de banca, unificados num cadastro único de clientes.", ["dominio"], """
A LF Joias atua em duas frentes: venda de peças prontas no varejo e serviços de banca (conserto e fabricação sob encomenda). Antes do sistema, os dois fluxos eram controlados separados e à mão; o sistema unifica os clientes num cadastro único.[^minimundo]

# Atores

- **Cliente:** compra produtos e solicita serviços com o mesmo cadastro.[^minimundo]
- **Administrador:** dono ou funcionário; gerencia estoque, catálogo, vendas e ordens de serviço de todos.[^minimundo]

# Entidades

[Cliente](../tabelas/cliente.md), [Produto](../tabelas/produto.md), [CatalogoServico](../tabelas/catalogoservico.md), [PedidoVenda](../tabelas/pedidovenda.md), [ItensPedido](../tabelas/itenspedido.md), [OrdemServico](../tabelas/ordemservico.md) e [Administrador](../tabelas/administrador.md).[^minimundo] As regras estão em [regras de negócio](regras-de-negocio.md).
""")

pagina("dominio/regras-de-negocio.md", "Regra de Negócio", "Regras de negócio do LF Joias",
 "As sete regras do minimundo e onde cada uma está implementada.", ["dominio", "regras"], """
| Regra do minimundo[^minimundo] | Onde está |
|---|---|
| 1. Cadastro único por CPF | `cpf UNIQUE` em [Cliente](../tabelas/cliente.md)[^sql-esquema] |
| 2. A venda reduz o estoque | [registrar_venda](../funcoes/registrar_venda.md) e `CHECK (estoque >= 0)`[^sql-transacoes] |
| 3. Pedido com total e status | total calculado pela função de venda; status Pendente, Pago ou Cancelado[^sql-transacoes] |
| 4. Catálogo de serviços com preço de referência | [CatalogoServico](../tabelas/catalogoservico.md); o orçamento da OS pode ser diferente[^sql-esquema] |
| 5. OS com natureza e etapas da banca | `CHECK` de `natureza` e `status` em [OrdemServico](../tabelas/ordemservico.md)[^sql-esquema] |
| 6. Cada cliente só vê o que é dele; admin vê tudo | políticas de [RLS](../conceitos/row-level-security.md)[^sql-rls-v2] |
| 7. Catálogo para autenticados; gestão só do admin | leitura `TO authenticated`, escrita do admin[^sql-rls-v2] |

O contexto do negócio está em [LF Joias](lf-joias.md).
""")

# ======================= COLEÇÕES MONGODB =======================
def colecao(nome, descricao, equivale, corpo):
    pagina(f"colecoes/{nome}.md", "Coleção MongoDB", nome, descricao, ["mongodb"],
           f"Equivale a {equivale} no modelo relacional.[^mongo-colecoes]\n\n" + corpo)

colecao("clientes", "Clientes da loja, com CPF de índice único.", "[Cliente](../tabelas/cliente.md)", """
# Validação

Campos obrigatórios `_id`, `nome`, `cpf` e `telefone`; o CPF precisa seguir o formato `000.000.000-00`. Índice `cpf_unico`.[^mongo-colecoes]

O teste 1 confirma que um CPF repetido é recusado com erro 11000.[^res-mongo]
""")
colecao("produtos", "Peças à venda, com estoque que não pode ficar negativo.", "[Produto](../tabelas/produto.md)", """
# Validação

`precoVenda` em Decimal128, `estoque` inteiro com mínimo 0 e `versao` inteiro. Índice por `tipo` e `metal` para a vitrine.[^mongo-colecoes]

A venda baixa o estoque com filtro `estoque >= quantidade` e `$inc` na mesma operação ([compensação](../conceitos/compensacao.md)).[^mongo-operacoes] O teste 12 confirma que estoque negativo é recusado pela validação.[^res-mongo]
""")
colecao("servicos", "Catálogo de serviços da banca com preço base e prazo.", "[CatalogoServico](../tabelas/catalogoservico.md)", """
# Validação

`nomeServico` obrigatório, `precoBase` em Decimal128 e `prazoMedioDias` inteiro não negativo.[^mongo-colecoes]
""")
colecao("pedidos", "Pedidos de venda com os itens embutidos e cópia do preço da compra.", "[PedidoVenda](../tabelas/pedidovenda.md) com [ItensPedido](../tabelas/itenspedido.md)", """
# Estrutura

- `cliente`: id do cliente e cópia do nome, para listar sem junção.[^mongo-colecoes]
- `itens`: lista com pelo menos um item; cada item guarda `produtoId`, nome, metal, quantidade e `precoUnitario`.[^mongo-colecoes]
- `status`: Pendente, Pago ou Cancelado.[^mongo-colecoes]
- Índice `pedidos_do_cliente` por cliente e data, para "meus pedidos".[^mongo-colecoes]

Por que embutir: [embutir ou referenciar](../conceitos/embutir-ou-referenciar.md). Sem RLS, a consulta exige o id do cliente (`pedidosDoCliente`).[^mongo-operacoes]
""")
colecao("ordens_servico", "Ordens de serviço da banca com cópia do serviço contratado.", "[OrdemServico](../tabelas/ordemservico.md)", """
# Estrutura

`clienteId` referencia o cliente; `servico` copia id, nome e preço base; `natureza` só aceita Reparo ou Encomenda; `status` só aceita as seis etapas da banca; `versao` serve ao [bloqueio otimista](../conceitos/bloqueio-otimista.md).[^mongo-colecoes]

O teste 11 confirma que uma natureza inválida é recusada com erro 121.[^res-mongo]
""")

# ======================= STORAGE =======================
pagina("storage/produtos.md", "Bucket de Storage", "Bucket produtos",
 "Fotos da vitrine; qualquer usuário logado baixa e só o administrador envia.", ["storage"], """
Bucket privado, até 5 MB por arquivo, só JPEG, PNG ou WebP. Caminho `<idProduto>/<arquivo>`.[^sql-storage]

# Políticas em storage.objects

| Política | Comando | Regra |
|---|---|---|
| `lfjoias_produtos_leitura` | SELECT | qualquer usuário logado |
| `lfjoias_produtos_envio` | INSERT | administrador, com pasta numérica |
| `lfjoias_produtos_alterar` | UPDATE | administrador |
| `lfjoias_produtos_apagar` | DELETE | administrador |

Fonte das políticas: script 05.[^sql-storage] O registro de cada foto fica em [ProdutoImagem](../tabelas/produtoimagem.md). O teste 44 confirma que um cliente não envia foto de produto.[^res-supabase]
""")

pagina("storage/os-fotos.md", "Bucket de Storage", "Bucket os-fotos",
 "Fotos do estado da peça ao entrar na banca; só o dono da OS e o administrador acessam.", ["storage"], """
Bucket privado, até 5 MB por arquivo, só JPEG, PNG ou WebP. Caminho `<idOS>/<arquivo>`.[^sql-storage]

# Políticas em storage.objects

| Política | Comando | Regra |
|---|---|---|
| `lfjoias_osfotos_leitura` | SELECT | administrador ou dono da OS da pasta |
| `lfjoias_osfotos_envio` | INSERT | administrador, com pasta numérica |
| `lfjoias_osfotos_alterar` | UPDATE | administrador |
| `lfjoias_osfotos_apagar` | DELETE | administrador |

A regra de leitura usa [is_owner_os](../funcoes/is_owner_os.md) com [id_da_pasta](../funcoes/id_da_pasta.md).[^sql-storage] Nos testes 42 e 45, o dono da OS acessou a foto e outro cliente não.[^res-supabase] O registro fica em [OSImagem](../tabelas/osimagem.md).
""")

# ======================= API =======================
pagina("api/api-do-catalogo.md", "API", "API do catálogo",
 "API Spring Boot que serve o catálogo com cache-aside em Redis e repassa compras ao Supabase.", ["api", "cache", "redis"], """
A API não guarda senha do banco: chama a API REST do Supabase com o token do usuário, então o RLS vale em toda consulta.[^api-supabase] Toda rota, menos `/status`, exige o token, conferido antes de olhar o cache.[^api-seguranca]

# Rotas

| Rota | O que faz | Cache |
|---|---|---|
| `GET /produtos` | lista o catálogo | sim |
| `GET /produtos/{id}` | um produto | sim |
| `PUT /produtos/{id}` | administrador altera; corpo com `versao` | apaga as chaves |
| `GET /servicos` | catálogo da banca | sim |
| `POST /vendas` | compra por [registrar_venda](../funcoes/registrar_venda.md) | apaga as chaves dos produtos vendidos |
| `GET /meus-pedidos` | pedidos do usuário logado | nunca |
| `GET /status` | saúde da API, sem login | não |

Rotas e cabeçalho `X-Cache`: controladores da API.[^api-controller][^api-vendas] Tempos de vida: 600 s para produto e 120 s para listas; tempo limite do Redis de 300 ms.[^api-config]

# Comportamento verificado

- 13 testes unitários sem falha.[^res-api-testes]
- Execução com Redis real: 401 sem token, MISS, HIT, INVALIDADO após o PUT, MISS na leitura seguinte, e 200 com o Redis desligado.[^res-api-execucao]
- Limitação: nessa execução a API REST do Supabase foi imitada por um servidor local.[^res-api-execucao]

Conceitos: [cache-aside](../conceitos/cache-aside.md) e [invalidação de cache](../conceitos/invalidacao-de-cache.md).
""")

# ======================= PLAYBOOKS =======================
pagina("playbooks/rodar-testes-rls.md", "Playbook", "Rodar os testes de RLS no Supabase",
 "Como aplicar os scripts e rodar os 46 testes automáticos no SQL Editor do Supabase.", ["testes", "supabase"], """
# Gatilho

Depois de alterar qualquer política, função ou tabela, ou antes de apresentar o projeto.

# Passos

1. No SQL Editor, rode os scripts 01 a 05 em ordem, se ainda não estiverem aplicados.[^readme]
2. Rode o arquivo de testes; ele cria o esquema `testes` e a função `testes.rodar()`.[^sql-testes]
3. Execute `SELECT * FROM testes.rodar();` e confira a linha TOTAL.[^sql-testes]
4. O resultado esperado é 46 de 46.[^res-supabase] Os testes desfazem tudo no fim; nenhum dado de teste fica no banco.[^sql-testes]

Por que funciona: [testar RLS trocando de role](../conceitos/testar-rls-trocando-de-role.md).
""")

pagina("playbooks/rodar-testes-mongo.md", "Playbook", "Rodar os testes do MongoDB",
 "Como recriar o banco lfjoias e conferir as 13 regras do modelo de documentos.", ["testes", "mongodb"], """
# Gatilho

Depois de alterar as coleções, os dados ou as operações do MongoDB.

# Passos

1. Tenha um MongoDB (local, Docker ou Atlas) e o `mongosh`.[^mongo-readme]
2. Na raiz do repositório, rode `mongosh "mongodb://localhost:27017/lfjoias" mongo/04_testes.js`.[^mongo-readme]
3. O script recria o banco e mostra OK ou FALHOU para cada regra; o esperado é 13 de 13.[^mongo-testes][^res-mongo]
""")

pagina("playbooks/rodar-api.md", "Playbook", "Rodar a API do catálogo",
 "Como testar e subir a API Spring Boot com Redis.", ["api", "testes"], """
# Gatilho

Para demonstrar o cache-aside ou depois de alterar a API.

# Passos

1. Tenha Java 21, Maven e um Redis (por exemplo `docker run -d -p 6379:6379 redis:7`).[^api-readme]
2. Testes: `cd api` e `mvn test`; o esperado é 13 testes sem falha.[^api-readme][^res-api-testes]
3. Para subir: defina `SUPABASE_PUBLISHABLE_KEY` e rode `mvn spring-boot:run`.[^api-readme]
4. Chame `GET /produtos/1` duas vezes com o token de um usuário logado e veja `X-Cache: MISS` e depois `HIT`.[^res-api-execucao]
""")

# ======================= CONSULTAS (respostas arquivadas) =======================
pagina("consultas/por-que-pedidos-nao-entram-no-cache.md", "Consulta", "Por que pedidos não entram no cache?",
 "Resposta arquivada: o Redis não aplica o RLS, então uma cópia compartilhada poderia ir para o cliente errado.", ["cache", "rls"], """
**Pergunta:** se o cache deixa a leitura mais rápida, por que a API não guarda os pedidos no Redis?

**Resposta:** porque o filtro por cliente está no banco. O RLS decide, linha a linha, o que cada usuário vê.[^sql-rls-v2] Uma cópia no Redis é igual para quem a buscar, e o Redis não conhece as políticas. A orientação geral do padrão é não usar cache compartilhado para dados sensíveis.[^az-cache-aside] Por isso a API só guarda o catálogo, que é igual para todos os usuários logados, e lê pedidos sempre do Supabase com o token do usuário.[^api-catalogo][^api-vendas]

Páginas relacionadas: [cache-aside](../conceitos/cache-aside.md) e [Row Level Security](../conceitos/row-level-security.md).
""")

pagina("consultas/o-que-os-testes-acharam-na-primeira-versao.md", "Consulta", "O que os testes acharam na primeira versão das políticas?",
 "Resposta arquivada: as 8 falhas dos testes contra as políticas FOR ALL e o que a revisão mudou.", ["rls", "testes"], """
**Pergunta:** o que estava errado no script 02?

**Resposta:** rodados contra a primeira versão, os testes passaram em 38 de 46.[^res-antigas] As falhas:

| Teste | O que aconteceu |
|---|---|
| 1. Visitante não lê o catálogo | o visitante leu os produtos |
| 2. Visitante não lê pedidos | não houve "acesso negado" (a consulta devolveu zero linhas) |
| 18. Cliente não altera status/valor do próprio pedido | 1 linha alterada |
| 19. Cliente não apaga o próprio pedido | o RLS deixou tentar; só a chave estrangeira impediu |
| 20. Cliente não cria pedido direto na tabela | criou |
| 23. Cliente não abre OS já como Pronto | abriu |
| 25. Cliente não altera o andamento da própria OS | 1 linha alterada |
| 31. Cliente não usa atualizar_os | alterou |

A causa é que `FOR ALL` vale também para UPDATE e DELETE do dono.[^sql-rls-v1] O script 03 separou as políticas por comando e tirou o acesso do visitante.[^sql-rls-v2] Depois disso: 46 de 46.[^res-supabase]
""")

pagina("consultas/relacional-ou-documentos.md", "Consulta", "Relacional ou documentos para o LF Joias?",
 "Resposta arquivada: comparação entre o PostgreSQL com RLS e o MongoDB para o mesmo domínio.", ["mongodb", "postgresql", "modelagem"], """
**Pergunta:** qual modelo serve melhor à joalheria?

| Aspecto | PostgreSQL (Supabase) | MongoDB |
|---|---|---|
| Isolamento entre clientes | no banco, por [RLS](../conceitos/row-level-security.md)[^sql-rls-v2] | na aplicação, filtro por cliente[^mongo-operacoes] |
| Venda de vários itens | uma transação[^sql-transacoes] | baixas atômicas por documento e [compensação](../conceitos/compensacao.md)[^mongo-operacoes] |
| Ler um pedido completo | junção de pedido, itens e produtos | um documento[^mongo-colecoes] |
| Preço histórico | `precoUnitario` em ItensPedido[^sql-esquema] | cópia no item embutido[^mongo-colecoes] |

**Resposta:** para isolamento entre clientes e venda com estoque, o relacional com RLS dá garantias mais fortes; para ler um pedido inteiro de uma vez, o documento é mais direto.
""")
