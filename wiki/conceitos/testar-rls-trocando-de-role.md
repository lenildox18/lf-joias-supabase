---
type: "Conceito"
title: "Testar RLS trocando de role"
description: "Por que testar políticas como dono da tabela não prova nada, e como o teste do LF Joias simula cada usuário."
tags: ["rls", "testes"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: pg-rls
    resource: "https://www.postgresql.org/docs/current/ddl-rowsecurity.html"
    title: "PostgreSQL: Row Security Policies"
  - id: sql-testes
    resource: "/raw/tests/testes_rls.sql"
    title: "Testes automáticos de RLS, venda, versão e Storage"
  - id: res-supabase
    resource: "/raw/resultados/testes_rls_supabase.txt"
    title: "Resultado dos testes SQL no projeto Supabase"
---

O dono da tabela ignora o RLS, a menos que a tabela use `FORCE ROW LEVEL SECURITY`.[^pg-rls] No SQL Editor do Supabase as consultas rodam como `postgres`, dono das tabelas do LF Joias, então ali tudo aparece.[^sql-testes]

# Como o teste faz

- Cria usuários, clientes, produtos e ordens de serviço temporários.[^sql-testes]
- Troca a role da transação para `authenticated` (ou `anon`) e define `request.jwt.claims` com o id do usuário, como a API do Supabase faz.[^sql-testes]
- Confere o que cada usuário vê e consegue alterar, guarda o resultado e, no fim, desfaz tudo lançando e capturando uma exceção.[^sql-testes]

Rodado no projeto Supabase: 46 de 46.[^res-supabase] Passo a passo em [rodar os testes de RLS](../playbooks/rodar-testes-rls.md).

[^pg-rls]: PostgreSQL: Row Security Policies
[^sql-testes]: Testes automáticos de RLS, venda, versão e Storage
[^res-supabase]: Resultado dos testes SQL no projeto Supabase
