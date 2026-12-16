---
titulo: Row Level Security
tipo: conceito
fontes: [sql/02_rls_e_policies.sql, sql/03_rls_por_comando.sql, tests/testes_rls.sql]
processo: llm-wiki
---

# Row Level Security (laboratório 1)

## O que é

Um filtro por linha aplicado pelo próprio PostgreSQL. Com RLS ligado, cada
consulta só alcança as linhas que alguma política libera para o usuário,
mesmo que a consulta não tenha `WHERE`.

- `USING` decide quais linhas **existentes** o comando alcança (SELECT, UPDATE, DELETE).
- `WITH CHECK` decide se a linha **nova ou alterada** pode ser gravada (INSERT, UPDATE).
- RLS ligado e nenhuma política = ninguém da API acessa a tabela.

## Como o banco sabe quem é o usuário

O Supabase entrega ao PostgreSQL o token de login, e `auth.uid()` devolve o
UUID do usuário. `Cliente.user_id` liga o cadastro da loja a esse UUID e a
tabela `Administrador` lista os UUIDs da equipe.[^v1]

## Como está no LF Joias

A primeira versão usava uma política `FOR ALL` por tabela ("dono ou admin").[^v1]
Isso deixava o cliente alterar e apagar os próprios pedidos e OS, inclusive o
status e o valor. A revisão separou as políticas por comando:[^v2]

| Tabela | Cliente | Administrador |
|---|---|---|
| [Cliente](../tabelas/cliente.md) | lê, cria e atualiza o próprio cadastro | tudo |
| [PedidoVenda](../tabelas/pedidovenda.md) e [ItensPedido](../tabelas/itenspedido.md) | só lê os próprios; compra pela função `registrar_venda` | tudo |
| [OrdemServico](../tabelas/ordemservico.md) | lê as próprias e abre solicitação com status `Aguardando Aprovacao` | tudo |
| [Produto](../tabelas/produto.md) e [CatalogoServico](../tabelas/catalogoservico.md) | lê | tudo |
| [Administrador](../tabelas/administrador.md) | nada | nada (só pelo SQL Editor) |

O visitante sem login (role `anon`) perdeu todo acesso, como pede a regra 7
do minimundo.[^v2] As funções são chamadas dentro de `(SELECT ...)` para o
PostgreSQL avaliá-las uma vez por consulta, não uma vez por linha.[^v2]

## Como é testado

`tests/testes_rls.sql` cria usuários de teste, troca a role para
`authenticated` com um token simulado, confere o que cada um vê e consegue
alterar e, no fim, desfaz tudo.[^testes] Testar direto no SQL Editor não
prova nada: lá a role é a dona das tabelas, e o dono ignora o RLS.

[^v1]: `sql/02_rls_e_policies.sql`
[^v2]: `sql/03_rls_por_comando.sql`
[^testes]: `tests/testes_rls.sql`
