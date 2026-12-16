---
type: "Laboratório"
title: "Laboratório 5: ACID, CAP e bloqueio otimista"
description: "Venda com baixa de estoque numa transação e ordem de serviço protegida contra atualização perdida."
tags: ["transacoes", "concorrencia"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: minimundo
    resource: "/raw/docs/MINIMUNDO.md"
    title: "Minimundo do LF Joias"
  - id: sql-transacoes
    resource: "/raw/sql/04_transacoes_e_versao.sql"
    title: "Script 04: venda transacional e versão"
  - id: res-supabase
    resource: "/raw/resultados/testes_rls_supabase.txt"
    title: "Resultado dos testes SQL no projeto Supabase"
---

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

[^minimundo]: Minimundo do LF Joias
[^sql-transacoes]: Script 04: venda transacional e versão
[^res-supabase]: Resultado dos testes SQL no projeto Supabase
