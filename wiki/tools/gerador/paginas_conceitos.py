from paginas_labs import pagina, P

pagina("conceitos/row-level-security.md", "Conceito", "Row Level Security",
 "Filtro por linha aplicado pelo PostgreSQL a cada consulta, conforme o usuário.", ["rls", "postgresql", "seguranca"], """
Além dos privilégios de tabela, uma tabela pode ter políticas de segurança por linha que limitam, por usuário, quais linhas as consultas devolvem e quais linhas os comandos de alteração podem inserir, atualizar ou apagar.[^pg-rls]

# Regras que importam

- Com RLS ligado e nenhuma política, vale uma negação padrão: nenhuma linha fica visível nem alterável.[^pg-rls]
- Superusuários e roles com `BYPASSRLS` ignoram o RLS; o dono da tabela também, a menos que a tabela use `FORCE ROW LEVEL SECURITY`.[^pg-rls]
- Políticas permissivas da mesma tabela se combinam com OR.[^pg-policy]
- No Supabase, `auth.uid()` devolve o id do usuário da requisição, e a documentação recomenda chamar funções dentro de `(select ...)` nas políticas para melhorar o desempenho.[^supa-rls]

# No LF Joias

A tabela [Administrador](../tabelas/administrador.md) tem RLS ligado e nenhuma política: nenhum usuário da API lê nem se insere nela.[^sql-rls-v1] As demais tabelas têm políticas por comando com `TO authenticated` e `(SELECT is_admin())`.[^sql-rls-v2]

Veja também [USING e WITH CHECK](using-e-with-check.md), [GRANT e RLS](grant-e-rls.md) e o [laboratório 1](../laboratorios/lab-1-rls.md).
""")

pagina("conceitos/using-e-with-check.md", "Conceito", "USING e WITH CHECK",
 "As duas expressões de uma política: quais linhas existentes o comando alcança e quais linhas podem ser gravadas.", ["rls", "postgresql"], """
- `USING` vale para as linhas que já existem: SELECT, UPDATE e DELETE só alcançam as linhas para as quais a expressão é verdadeira. As demais são ignoradas sem erro.[^pg-policy]
- `WITH CHECK` vale para as linhas novas ou alteradas, em INSERT e UPDATE. Se a expressão for falsa, o comando falha com erro.[^pg-policy]
- Num UPDATE, as duas valem: a linha antiga precisa passar no `USING` e a nova no `WITH CHECK`.[^pg-policy]

# Exemplo no LF Joias

A política `ordemservico_solicitar` deixa o cliente abrir uma ordem de serviço só para si mesmo, com status `Aguardando Aprovacao` e sem orçamento nem datas:[^sql-rls-v2]

```sql
CREATE POLICY "ordemservico_solicitar" ON OrdemServico
    FOR INSERT TO authenticated
    WITH CHECK (
        is_owner_cliente(idCliente)
        AND status = 'Aguardando Aprovacao'
        AND valorOrcamento IS NULL
        AND previsaoEntrega IS NULL
        AND dataConclusao IS NULL
    );
```

Nos testes, abrir a OS já como "Pronto" ou em nome de outro cliente foi bloqueado pelo `WITH CHECK`.[^res-supabase] A tabela é [OrdemServico](../tabelas/ordemservico.md).
""")

pagina("conceitos/security-definer.md", "Conceito", "SECURITY DEFINER",
 "Função que roda com os privilégios do dono, usada pelas políticas para consultar tabelas protegidas.", ["postgresql", "funcoes", "seguranca"], """
Uma função `SECURITY DEFINER` executa com os privilégios do usuário que a criou, e não de quem a chama. A documentação do PostgreSQL recomenda fixar o `search_path` dessas funções para que um usuário não consiga criar objetos que mudem o comportamento delas.[^pg-funcao]

# No LF Joias

As funções [is_admin](../funcoes/is_admin.md), [is_owner_cliente](../funcoes/is_owner_cliente.md), [is_owner_pedido](../funcoes/is_owner_pedido.md) e [is_owner_os](../funcoes/is_owner_os.md) usam `SECURITY DEFINER` e `SET search_path = public`.[^sql-rls-v1][^sql-rls-v2] Assim `is_admin` consegue ler a tabela [Administrador](../tabelas/administrador.md), que não tem política. `is_owner_pedido` existe porque [ItensPedido](../tabelas/itenspedido.md) não tem a coluna do cliente.[^explicacao]

A função de venda [registrar_venda](../funcoes/registrar_venda.md) também é `SECURITY DEFINER`, mas sempre usa o cliente do usuário logado; só o administrador escolhe outro cliente.[^sql-transacoes]
""")

pagina("conceitos/grant-e-rls.md", "Conceito", "GRANT e RLS",
 "GRANT decide se a role pode tentar a operação na tabela; o RLS decide quais linhas ela alcança.", ["postgresql", "seguranca"], """
O RLS é aplicado além dos privilégios comuns de tabela: a role precisa do privilégio para tentar o comando, e só então as políticas filtram as linhas.[^pg-rls]

# No LF Joias

- O script 03 retira todo acesso da role `anon` (visitante sem login) às tabelas da loja e concede SELECT, INSERT, UPDATE e DELETE à role `authenticated`.[^sql-rls-v2]
- Com isso, o visitante recebe "acesso negado" ao catálogo e aos pedidos, e não consegue comprar.[^res-supabase]
- O minimundo diz que o catálogo é para "qualquer usuário autenticado".[^minimundo]

Veja [Row Level Security](row-level-security.md).
""")

pagina("conceitos/testar-rls-trocando-de-role.md", "Conceito", "Testar RLS trocando de role",
 "Por que testar políticas como dono da tabela não prova nada, e como o teste do LF Joias simula cada usuário.", ["rls", "testes"], """
O dono da tabela ignora o RLS, a menos que a tabela use `FORCE ROW LEVEL SECURITY`.[^pg-rls] No SQL Editor do Supabase as consultas rodam como `postgres`, dono das tabelas do LF Joias, então ali tudo aparece.[^sql-testes]

# Como o teste faz

- Cria usuários, clientes, produtos e ordens de serviço temporários.[^sql-testes]
- Troca a role da transação para `authenticated` (ou `anon`) e define `request.jwt.claims` com o id do usuário, como a API do Supabase faz.[^sql-testes]
- Confere o que cada usuário vê e consegue alterar, guarda o resultado e, no fim, desfaz tudo lançando e capturando uma exceção.[^sql-testes]

Rodado no projeto Supabase: 46 de 46.[^res-supabase] Passo a passo em [rodar os testes de RLS](../playbooks/rodar-testes-rls.md).
""")

pagina("conceitos/embutir-ou-referenciar.md", "Conceito", "Embutir ou referenciar",
 "A decisão central da modelagem em documentos: guardar o dado relacionado dentro do documento ou ligar por id.", ["mongodb", "modelagem"], """
- **Embutir** guarda os dados relacionados no mesmo documento. A aplicação lê tudo de uma vez, com menos consultas.[^mongo-embutir]
- **Referenciar** guarda o id do outro documento. É preferível quando embutir duplicaria dados sem ganho de leitura que compense, por exemplo quando o dado embutido muda com frequência.[^mongo-referencia]
- Um documento BSON tem tamanho máximo de 16 MB, o que impede listas que crescem sem limite dentro de um documento.[^mongo-limites]

# No LF Joias

| Relação | Escolha | Motivo |
|---|---|---|
| Itens do pedido | embutidos em [pedidos](../colecoes/pedidos.md) | sempre lidos com o pedido, não existem sem ele |
| Preço e nome no item | copiados | o pedido registra o momento da compra |
| Cliente do pedido | referenciado (id e cópia do nome) | o cliente existe sozinho e tem muitos pedidos |
| Serviço da OS | copiado em [ordens_servico](../colecoes/ordens_servico.md) | o catálogo pode mudar depois |

As escolhas estão comentadas no script de coleções e fazem parte do [laboratório 2](../laboratorios/lab-2-mongodb.md).[^mongo-colecoes] O teste 8 confirma que mudar o preço do produto não altera o pedido antigo.[^res-mongo]
""")

pagina("conceitos/compensacao.md", "Conceito", "Compensação",
 "Desfazer à mão, na aplicação, as operações já feitas quando um passo seguinte falha.", ["mongodb", "transacoes"], """
No MongoDB, uma escrita num único documento é atômica; uma operação que altera vários documentos não é atômica como um todo, a menos que use transação.[^mongo-atomicidade]

# No LF Joias

A venda no MongoDB baixa o estoque produto a produto com `findOneAndUpdate` (filtro `estoque >= quantidade` e `$inc` negativo na mesma operação). Se algum item falhar, as baixas já feitas são devolvidas.[^mongo-operacoes] O teste 6 mostra a venda recusada com o estoque do primeiro item devolvido.[^res-mongo]

**Ponto fraco:** se a aplicação cair entre a baixa e a gravação do pedido, ninguém devolve o estoque.[^mongo-operacoes] No PostgreSQL a mesma venda é uma transação, em [registrar_venda](../funcoes/registrar_venda.md). Veja [ACID](acid.md).
""")

pagina("conceitos/cache-aside.md", "Conceito", "Cache-aside",
 "Padrão em que a aplicação lê do cache, busca no banco quando não acha e invalida a cópia ao escrever.", ["cache", "redis"], """
No cache-aside a aplicação carrega o dado no cache sob demanda: tenta o cache; num MISS, lê do banco, guarda no cache e devolve. Ao alterar, grava no banco e depois remove a cópia do cache.[^az-cache-aside]

O padrão pode não servir para dados sensíveis num cache compartilhado por vários usuários; esses dados devem vir sempre da fonte.[^az-cache-aside]

# No LF Joias

- A [API do catálogo](../api/api-do-catalogo.md) aplica o padrão a produtos e serviços.[^api-catalogo]
- Pedidos e ordens de serviço nunca passam pelo cache, porque o Redis não aplica o RLS.[^api-catalogo]
- O cabeçalho `X-Cache` mostra `HIT`, `MISS`, `INVALIDADO` ou `BYPASS`.[^api-controller]

Veja [invalidação de cache](invalidacao-de-cache.md) e o [laboratório 3](../laboratorios/lab-3-cache-aside.md).
""")

pagina("conceitos/invalidacao-de-cache.md", "Conceito", "Invalidação de cache",
 "Quando e em que ordem apagar a cópia do cache para não servir dado velho.", ["cache"], """
- A ordem importa: atualize o banco antes de remover o item do cache. Se remover antes, outra leitura pode buscar o valor antigo e recolocá-lo no cache.[^az-cache-aside]
- Mesmo assim, entre a escrita e a próxima leitura existe uma janela curta em que alguém pode ver o dado antigo; um tempo de expiração limita quanto tempo uma cópia velha sobrevive.[^az-cache-aside][^az-caching]

# No LF Joias

- A atualização de produto apaga as chaves depois que o Supabase confirma a escrita.[^api-catalogo]
- Uma venda apaga as chaves dos produtos vendidos, porque o estoque mudou.[^api-vendas]
- As chaves expiram em 600 segundos (produto) e 120 segundos (listas).[^api-config]
- Na execução real, a leitura seguinte a uma atualização foi MISS.[^res-api-execucao]
""")

pagina("conceitos/object-storage.md", "Conceito", "Object storage",
 "Arquivos guardados em buckets fora do banco, com o caminho no banco e acesso controlado por políticas.", ["storage", "supabase"], """
O Supabase Storage controla o acesso aos arquivos com políticas de RLS na tabela `storage.objects`; sem política, nenhum envio ou leitura é permitido em buckets privados.[^supa-storage] Para entregar um arquivo de bucket privado, a aplicação gera uma URL assinada, que vale por tempo limitado.[^supa-download]

# No LF Joias

| Bucket | Caminho | Quem baixa | Quem envia |
|---|---|---|---|
| [produtos](../storage/produtos.md) | `<idProduto>/<arquivo>` | qualquer usuário logado | administrador |
| [os-fotos](../storage/os-fotos.md) | `<idOS>/<arquivo>` | dono da OS e administrador | administrador |

Os dois buckets são privados, aceitam só JPEG, PNG ou WebP e até 5 MB.[^sql-storage] O banco guarda o caminho em [ProdutoImagem](../tabelas/produtoimagem.md) e [OSImagem](../tabelas/osimagem.md); a URL não é guardada porque expira.[^sql-storage] Veja o [laboratório 4](../laboratorios/lab-4-object-storage.md).
""")

pagina("conceitos/acid.md", "Conceito", "ACID",
 "Atomicidade, consistência, isolamento e durabilidade aplicados à venda do LF Joias.", ["transacoes", "postgresql"], """
Uma transação agrupa vários passos numa operação de tudo ou nada: se algo falha no meio, nenhum dos passos fica gravado.[^pg-transacao]

| Propriedade | Na venda do LF Joias |
|---|---|
| Atomicidade | [registrar_venda](../funcoes/registrar_venda.md) cria pedido, itens e baixa estoque juntos; uma falha desfaz tudo[^sql-transacoes] |
| Consistência | `CHECK (estoque >= 0)`, `CHECK (quantidade > 0)` e status do pedido restrito[^sql-transacoes] |
| Isolamento | ver abaixo |
| Durabilidade | depois do commit, a venda fica gravada[^pg-transacao] |

# Isolamento na baixa de estoque

No nível padrão (Read Committed), um UPDATE que encontra uma linha já alterada por outra transação em andamento espera por ela e depois reavalia a condição sobre a versão nova da linha.[^pg-isolamento] Por isso `UPDATE ... WHERE estoque >= quantidade` não deixa duas compras levarem o último item.[^sql-transacoes] Os produtos são processados em ordem de id para que duas vendas travem as linhas na mesma ordem.[^sql-transacoes]

No teste 12, a venda com um item sem estoque não baixou o estoque do outro item.[^res-supabase] Veja o [laboratório 5](../laboratorios/lab-5-acid-cap.md).
""")

pagina("conceitos/bloqueio-otimista.md", "Conceito", "Bloqueio otimista",
 "Evitar a atualização perdida conferindo, na hora de salvar, se a versão lida ainda é a do banco.", ["concorrencia"], """
Atualização perdida: duas pessoas abrem o mesmo registro e a segunda a salvar apaga a mudança da primeira. Com bloqueio otimista, cada registro tem uma versão; a gravação só acontece se a versão ainda for a que foi lida.[^sql-transacoes]

A alternativa pessimista é `SELECT ... FOR UPDATE`, que trava as linhas até o fim da transação.[^pg-bloqueio] Para uma tela aberta por minutos, isso manteria a linha e uma conexão presas.

# No LF Joias

- **PostgreSQL:** coluna `versao` em [OrdemServico](../tabelas/ordemservico.md) e [Produto](../tabelas/produto.md), somada a cada UPDATE pelo gatilho [incrementar_versao](../funcoes/incrementar_versao.md); [atualizar_os](../funcoes/atualizar_os.md) devolve o erro 40001 quando a versão mudou.[^sql-transacoes] Testes 32 a 34.[^res-supabase]
- **MongoDB:** `atualizarOS` filtra por `versao` e usa `$inc`.[^mongo-operacoes] Testes 9 e 10.[^res-mongo]
- **API:** `PUT /produtos/{id}` com versão antiga devolve 409.[^api-catalogo]
""")

pagina("conceitos/cap.md", "Conceito", "CAP",
 "Num sistema distribuído com partição de rede, escolher entre consistência e disponibilidade.", ["distribuido", "cache"], """
O teorema CAP diz que um sistema distribuído oferece no máximo duas de três garantias: consistência, disponibilidade e tolerância a partição. Como partições de rede acontecem, a escolha real é entre consistência e disponibilidade.[^az-caching] A maioria dos caches distribuídos, incluindo o Redis, prioriza disponibilidade, então uma leitura pode trazer dado velho.[^az-caching]

# No LF Joias

- **Catálogo:** tolera uma cópia um pouco atrasada no [cache](cache-aside.md), com tempo de expiração.[^api-config]
- **Venda e estoque:** exigem o valor correto; por isso a venda nunca usa o cache e roda numa transação.[^api-vendas][^sql-transacoes]

O projeto usa uma única instância do PostgreSQL; o raciocínio vale para o conjunto API, Redis e banco.
""")

pagina("conceitos/llm-wiki.md", "Conceito", "LLM Wiki",
 "Base de conhecimento em Markdown que um LLM escreve e mantém a partir de fontes brutas.", ["llm-wiki"], """
Na proposta de Andrej Karpathy, o LLM não apenas busca trechos na hora da pergunta: ele compila as fontes numa wiki persistente e mantém essa wiki.[^karpathy]

# Três camadas

1. **Fontes brutas:** documentos originais, que o LLM lê e nunca altera.[^karpathy]
2. **Wiki:** páginas em Markdown escritas e atualizadas pelo LLM (resumos, conceitos, entidades, comparações).[^karpathy]
3. **Esquema:** um arquivo como `AGENTS.md` com a estrutura, as convenções e os fluxos de trabalho.[^karpathy]

# Operações

- **Ingerir:** ler uma fonte nova, escrever ou atualizar as páginas afetadas, o índice e o log.[^karpathy]
- **Consultar:** responder a partir da wiki, com citações, e arquivar respostas úteis como páginas novas.[^karpathy]
- **Verificar (lint):** procurar contradições, afirmações velhas, páginas órfãs e referências faltando.[^karpathy]

`index.md` é o catálogo de conteúdo e `log.md` o registro cronológico.[^karpathy] Esta wiki segue o formato [OKF](okf.md); veja o [laboratório 6](../laboratorios/lab-6-llm-wiki.md).
""")

pagina("conceitos/okf.md", "Conceito", "Open Knowledge Format (OKF)",
 "Especificação aberta que formaliza a LLM Wiki como pastas de Markdown com frontmatter YAML.", ["okf", "llm-wiki"], """
Um bundle OKF é uma árvore de arquivos Markdown. Cada conceito é um arquivo com frontmatter YAML cujo único campo obrigatório é `type`.[^okf]

# Regras usadas nesta wiki (v0.3)

- `index.md` e `log.md` são nomes reservados; o `index.md` da raiz declara `okf_version: "0.3"`.[^okf]
- `sources` lista as fontes de cada conceito; cada afirmação cita a fonte com nota de rodapé cujo rótulo é o `id` da fonte.[^okf]
- `generated` registra quem escreveu e quando; `verified` registra quem conferiu. O nível de confiança vem só de verificações iguais ou posteriores à última geração, e só `human:` dá o nível "revisado por humano".[^okf]
- `log.md` agrupa entradas por data, a mais recente primeiro, sem frontmatter.[^okf]
- Arquivos que não terminam em `.md` são assets, como as fontes brutas em `raw/`.[^okf]

As páginas desta wiki têm `generated` e nenhum `verified`: foram escritas por um LLM e ainda não foram conferidas por uma pessoa. Veja [LLM Wiki](llm-wiki.md).
""")
