# Explicação das Políticas de RLS — LF Joias

## Por que Row Level Security?

Sem RLS, qualquer conexão autenticada no banco consegue ler e alterar QUALQUER linha de
QUALQUER tabela. O RLS adiciona um filtro obrigatório em cada consulta: mesmo que o
usuário rode `SELECT * FROM PedidoVenda`, o banco só devolve as linhas que a política
permitir para aquele usuário específico.

## As peças da solução

### 1. Ligar um Cliente a um login real

```sql
ALTER TABLE Cliente ADD COLUMN user_id UUID UNIQUE REFERENCES auth.users(id);
```

Sem essa coluna, o banco não tem como saber "esse cliente cadastrado corresponde a qual
usuário logado?". `auth.users` é a tabela de autenticação do próprio Supabase.

### 2. Tabela Administrador

```sql
CREATE TABLE Administrador (idUsuario UUID PRIMARY KEY REFERENCES auth.users(id));
```

Guarda só os UUIDs de quem é dono/funcionário da loja. Ela **não recebe nenhuma
política** — de propósito. Com RLS ativado e zero políticas, a tabela fica
inacessível para qualquer usuário comum (cliente ou não), e só quem tem acesso total ao
banco (o SQL Editor do painel, por exemplo) consegue inserir ou remover um
administrador. Isso evita que um cliente se autopromova a admin.

### 3. Funções auxiliares

Em vez de repetir a mesma subconsulta em toda política, três funções concentram a
lógica:

- `is_admin()` — verifica se o usuário logado está na tabela `Administrador`.
- `is_owner_cliente(id)` — verifica se o `idCliente` informado pertence ao usuário
  logado.
- `is_owner_pedido(id)` — verifica se o `idPedido` informado pertence (via `Cliente`)
  ao usuário logado. É necessária porque `ItensPedido` não tem uma coluna `idCliente`
  direta — só chega ao cliente através do pedido.

Todas usam `SECURITY DEFINER`, o que significa que elas enxergam a tabela
`Administrador` mesmo essa tabela não tendo política nenhuma para o usuário comum — a
função roda com privilégio elevado só para fazer essa checagem pontual.

### 4. As políticas

Cada política segue a fórmula **"é admin OU é dono da linha"**, usando `FOR ALL` para
cobrir SELECT, INSERT, UPDATE e DELETE numa única regra (em vez de 4 políticas
separadas por tabela):

| Tabela | Política | Regra |
|---|---|---|
| Cliente | `cliente_dono_ou_admin` | `is_admin() OR user_id = auth.uid()` |
| PedidoVenda | `pedidovenda_dono_ou_admin` | `is_admin() OR is_owner_cliente(idCliente)` |
| ItensPedido | `itenspedido_dono_ou_admin` | `is_admin() OR is_owner_pedido(idPedido)` |
| OrdemServico | `ordemservico_dono_ou_admin` | `is_admin() OR is_owner_cliente(idCliente)` |

Exceção — catálogo público, só admin escreve:

| Tabela | Políticas | Regra |
|---|---|---|
| Produto | `produto_leitura_publica` (SELECT) | `true` (todo mundo lê) |
| Produto | `produto_escrita_admin` (ALL) | `is_admin()` |
| CatalogoServico | `catalogoservico_leitura_publica` (SELECT) | `true` |
| CatalogoServico | `catalogoservico_escrita_admin` (ALL) | `is_admin()` |

Total: **8 políticas** para as 6 tabelas do domínio, mais a tabela `Administrador` sem
política nenhuma (bloqueio total por design).

### 5. Permissões (GRANT)

RLS decide *quais linhas* uma role enxerga; o `GRANT` decide *se* a role pode sequer
tentar a operação na tabela. Os dois trabalham juntos:

- `anon` (visitante sem login): só consegue ler o catálogo (`Produto`,
  `CatalogoServico`).
- `authenticated` (usuário logado): pode operar em todas as tabelas — mas o que
  cada um efetivamente vê/edita continua sendo filtrado pelas políticas de RLS.

## Revisão: políticas por comando (`sql/03_rls_por_comando.sql`)

A versão acima, com uma política `FOR ALL` por tabela, tinha um problema: como
`FOR ALL` cobre também UPDATE e DELETE, o dono de um pedido podia mudar o status
para "Pago", alterar o valor ou apagar o pedido. O script 03 substitui as políticas:

| Tabela | Política | Comando | Quem |
|---|---|---|---|
| Cliente | `cliente_select`, `cliente_insert`, `cliente_update` | SELECT, INSERT, UPDATE | dono ou admin |
| Cliente | `cliente_delete` | DELETE | só admin |
| PedidoVenda | `pedidovenda_select` | SELECT | dono ou admin |
| PedidoVenda | `pedidovenda_admin` | ALL | só admin |
| ItensPedido | `itenspedido_select` | SELECT | dono do pedido ou admin |
| ItensPedido | `itenspedido_admin` | ALL | só admin |
| OrdemServico | `ordemservico_select` | SELECT | dono ou admin |
| OrdemServico | `ordemservico_solicitar` | INSERT | dono, só com status `Aguardando Aprovacao` e sem valor/datas |
| OrdemServico | `ordemservico_admin` | ALL | só admin |
| Produto, CatalogoServico | `*_leitura` | SELECT | qualquer usuário logado |
| Produto, CatalogoServico | `*_admin` | ALL | só admin |

Outras mudanças:

- O cliente compra pela função `registrar_venda` (`sql/04_transacoes_e_versao.sql`),
  que calcula o total pelo preço do banco e baixa o estoque na mesma transação.
- O visitante (`anon`) perdeu todo acesso. O minimundo diz que o catálogo é para
  "qualquer usuário autenticado", e no Supabase as tabelas novas recebem GRANT para
  `anon` por padrão; o script 03 revoga esse acesso.
- Todas as políticas têm `TO authenticated` e chamam `(SELECT is_admin())`, para o
  PostgreSQL avaliar a função uma vez por consulta, não uma vez por linha.
- Nova função `is_owner_os(id)`, usada também pelas políticas do Storage.
- Índices em `PedidoVenda.idCliente`, `ItensPedido.idPedido` e `OrdemServico.idCliente`,
  colunas consultadas pelas políticas.

## Testes automáticos (`tests/testes_rls.sql`)

`SELECT * FROM testes.rodar();` cria usuários e dados de teste, entra como cada
usuário (role `authenticated` com token simulado, como a API do Supabase faz),
confere 46 situações e desfaz tudo no fim. Rodado contra as políticas antigas
(só o script 02), o mesmo teste acusa 8 falhas, entre elas o cliente alterar o
status e apagar o próprio pedido; com o script 03, passa 46 de 46.

## Avisos do Security Advisor do Supabase (esperados)

- **"RLS Enabled No Policy" em `Administrador`**: proposital. Sem política, nenhum
  usuário da API lê ou altera a tabela.
- **"Signed-In Users Can Execute SECURITY DEFINER Function"**: proposital.
  `registrar_venda` e `cancelar_pedido` precisam ser chamadas por usuários logados (a
  segunda confere internamente se é admin). `is_admin`, `is_owner_cliente`,
  `is_owner_pedido` e `is_owner_os` são usadas dentro das políticas, que rodam com a
  role de quem consulta; elas só respondem verdadeiro ou falso sobre o próprio usuário.
  A API do laboratório 3 usa `is_admin` para diferenciar "sem permissão" de "conflito".

## Como isso foi testado (primeira versão)

Usando a ferramenta de **User Impersonation** do Supabase (Table Editor), foi possível
simular o acesso de diferentes usuários sem precisar construir uma aplicação:

1. Impersonando um cliente comum → só aparecem os pedidos e OS daquele cliente.
2. Impersonando outro cliente → aparecem apenas os dele, nunca os do primeiro.
3. Impersonando o usuário cadastrado em `Administrador` → todos os registros de
   todos os clientes ficam visíveis.
4. Sem impersonation (anon) → tabelas de dados pessoais retornam vazias; catálogo
   continua visível.

A consulta `SELECT * FROM pg_policies;` foi usada para conferir que todas as políticas
foram criadas corretamente no banco.
