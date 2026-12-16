---
titulo: ACID e bloqueio otimista
tipo: conceito
fontes: [sql/04_transacoes_e_versao.sql, tests/testes_rls.sql]
processo: llm-wiki
---

# ACID e bloqueio otimista (laboratório 5)

## Venda numa transação

`registrar_venda` cria o [pedido](../tabelas/pedidovenda.md), os
[itens](../tabelas/itenspedido.md) e baixa o estoque do
[produto](../tabelas/produto.md) numa única chamada; qualquer erro desfaz tudo.[^lab5]

| Propriedade | Como aparece |
|---|---|
| Atomicidade | Se um item não tem estoque, nem o pedido nem as baixas anteriores ficam gravados |
| Consistência | `CHECK (estoque >= 0)`, `CHECK (quantidade > 0)` e status do pedido restrito |
| Isolamento | `UPDATE ... WHERE estoque >= quantidade` trava a linha: duas compras do último item não passam as duas |
| Durabilidade | Depois do commit, a venda sobrevive a uma queda |

O preço vem do banco (`precoVenda`), nunca de quem chama, e os produtos são
processados em ordem de id para que duas vendas travem as linhas na mesma
ordem e não entrem em deadlock.[^lab5] `cancelar_pedido`, só do
administrador, devolve o estoque também numa transação.[^lab5]

## Bloqueio otimista

Problema: dois funcionários abrem a mesma [OS](../tabelas/ordemservico.md);
o segundo a salvar apagaria a mudança do primeiro (atualização perdida).

Solução: coluna `versao`, que um gatilho soma a cada UPDATE. `atualizar_os`
só grava se a versão enviada ainda for a do banco; senão devolve o erro
`40001` (conflito).[^lab5] É "otimista" porque não trava a linha enquanto a
tela está aberta; só confere na hora de salvar.

## CAP

O catálogo pode tolerar uma cópia um pouco atrasada (veja
[cache-aside](cache-aside.md)); venda e estoque não. O projeto usa uma única
instância do PostgreSQL, então isso é um critério de projeto, não uma
configuração de banco distribuído.

[^lab5]: `sql/04_transacoes_e_versao.sql`
