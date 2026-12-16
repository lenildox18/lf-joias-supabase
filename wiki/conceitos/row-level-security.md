---
type: "Conceito"
title: "Row Level Security"
description: "Filtro por linha aplicado pelo PostgreSQL a cada consulta, conforme o usuário."
tags: ["rls", "postgresql", "seguranca"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: pg-rls
    resource: "https://www.postgresql.org/docs/current/ddl-rowsecurity.html"
    title: "PostgreSQL: Row Security Policies"
  - id: pg-policy
    resource: "https://www.postgresql.org/docs/current/sql-createpolicy.html"
    title: "PostgreSQL: CREATE POLICY"
  - id: supa-rls
    resource: "https://supabase.com/docs/guides/database/postgres/row-level-security"
    title: "Supabase: Row Level Security"
  - id: sql-rls-v1
    resource: "/raw/sql/02_rls_e_policies.sql"
    title: "Script 02: RLS, primeira versão (FOR ALL)"
  - id: sql-rls-v2
    resource: "/raw/sql/03_rls_por_comando.sql"
    title: "Script 03: políticas por comando"
---

Além dos privilégios de tabela, uma tabela pode ter políticas de segurança por linha que limitam, por usuário, quais linhas as consultas devolvem e quais linhas os comandos de alteração podem inserir, atualizar ou apagar.[^pg-rls]

# Regras que importam

- Com RLS ligado e nenhuma política, vale uma negação padrão: nenhuma linha fica visível nem alterável.[^pg-rls]
- Superusuários e roles com `BYPASSRLS` ignoram o RLS; o dono da tabela também, a menos que a tabela use `FORCE ROW LEVEL SECURITY`.[^pg-rls]
- Políticas permissivas da mesma tabela se combinam com OR.[^pg-policy]
- No Supabase, `auth.uid()` devolve o id do usuário da requisição, e a documentação recomenda chamar funções dentro de `(select ...)` nas políticas para melhorar o desempenho.[^supa-rls]

# No LF Joias

A tabela [Administrador](../tabelas/administrador.md) tem RLS ligado e nenhuma política: nenhum usuário da API lê nem se insere nela.[^sql-rls-v1] As demais tabelas têm políticas por comando com `TO authenticated` e `(SELECT is_admin())`.[^sql-rls-v2]

Veja também [USING e WITH CHECK](using-e-with-check.md), [GRANT e RLS](grant-e-rls.md) e o [laboratório 1](../laboratorios/lab-1-rls.md).

[^pg-rls]: PostgreSQL: Row Security Policies
[^pg-policy]: PostgreSQL: CREATE POLICY
[^supa-rls]: Supabase: Row Level Security
[^sql-rls-v1]: Script 02: RLS, primeira versão (FOR ALL)
[^sql-rls-v2]: Script 03: políticas por comando
