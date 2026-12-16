---
type: "Conceito"
title: "GRANT e RLS"
description: "GRANT decide se a role pode tentar a operação na tabela; o RLS decide quais linhas ela alcança."
tags: ["postgresql", "seguranca"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: pg-rls
    resource: "https://www.postgresql.org/docs/current/ddl-rowsecurity.html"
    title: "PostgreSQL: Row Security Policies"
  - id: sql-rls-v2
    resource: "/raw/sql/03_rls_por_comando.sql"
    title: "Script 03: políticas por comando"
  - id: res-supabase
    resource: "/raw/resultados/testes_rls_supabase.txt"
    title: "Resultado dos testes SQL no projeto Supabase"
  - id: minimundo
    resource: "/raw/docs/MINIMUNDO.md"
    title: "Minimundo do LF Joias"
---

O RLS é aplicado além dos privilégios comuns de tabela: a role precisa do privilégio para tentar o comando, e só então as políticas filtram as linhas.[^pg-rls]

# No LF Joias

- O script 03 retira todo acesso da role `anon` (visitante sem login) às tabelas da loja e concede SELECT, INSERT, UPDATE e DELETE à role `authenticated`.[^sql-rls-v2]
- Com isso, o visitante recebe "acesso negado" ao catálogo e aos pedidos, e não consegue comprar.[^res-supabase]
- O minimundo diz que o catálogo é para "qualquer usuário autenticado".[^minimundo]

Veja [Row Level Security](row-level-security.md).

[^pg-rls]: PostgreSQL: Row Security Policies
[^sql-rls-v2]: Script 03: políticas por comando
[^res-supabase]: Resultado dos testes SQL no projeto Supabase
[^minimundo]: Minimundo do LF Joias
