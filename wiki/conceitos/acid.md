---
type: "Conceito"
title: "ACID"
description: "Atomicidade, consistência, isolamento e durabilidade aplicados à venda do LF Joias."
tags: ["transacoes", "postgresql"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: pg-transacao
    resource: "https://www.postgresql.org/docs/current/tutorial-transactions.html"
    title: "PostgreSQL: Transactions (tutorial)"
  - id: sql-transacoes
    resource: "/raw/sql/04_transacoes_e_versao.sql"
    title: "Script 04: venda transacional e versão"
  - id: pg-isolamento
    resource: "https://www.postgresql.org/docs/current/transaction-iso.html"
    title: "PostgreSQL: Transaction Isolation"
  - id: res-supabase
    resource: "/raw/resultados/testes_rls_supabase.txt"
    title: "Resultado dos testes SQL no projeto Supabase"
---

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

[^pg-transacao]: PostgreSQL: Transactions (tutorial)
[^sql-transacoes]: Script 04: venda transacional e versão
[^pg-isolamento]: PostgreSQL: Transaction Isolation
[^res-supabase]: Resultado dos testes SQL no projeto Supabase
