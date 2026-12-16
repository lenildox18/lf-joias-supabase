---
type: "Consulta"
title: "O que os testes acharam na primeira versão das políticas?"
description: "Resposta arquivada: as 8 falhas dos testes contra as políticas FOR ALL e o que a revisão mudou."
tags: ["rls", "testes"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: res-antigas
    resource: "/raw/resultados/testes_rls_politicas_antigas.txt"
    title: "Resultado dos testes SQL contra a primeira versão das políticas"
  - id: sql-rls-v1
    resource: "/raw/sql/02_rls_e_policies.sql"
    title: "Script 02: RLS, primeira versão (FOR ALL)"
  - id: sql-rls-v2
    resource: "/raw/sql/03_rls_por_comando.sql"
    title: "Script 03: políticas por comando"
  - id: res-supabase
    resource: "/raw/resultados/testes_rls_supabase.txt"
    title: "Resultado dos testes SQL no projeto Supabase"
---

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

[^res-antigas]: Resultado dos testes SQL contra a primeira versão das políticas
[^sql-rls-v1]: Script 02: RLS, primeira versão (FOR ALL)
[^sql-rls-v2]: Script 03: políticas por comando
[^res-supabase]: Resultado dos testes SQL no projeto Supabase
