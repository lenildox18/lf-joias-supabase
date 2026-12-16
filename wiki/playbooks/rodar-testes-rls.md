---
type: "Playbook"
title: "Rodar os testes de RLS no Supabase"
description: "Como aplicar os scripts e rodar os 46 testes automáticos no SQL Editor do Supabase."
tags: ["testes", "supabase"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: readme
    resource: "/raw/README.md"
    title: "README do repositório lf-joias-supabase"
  - id: sql-testes
    resource: "/raw/tests/testes_rls.sql"
    title: "Testes automáticos de RLS, venda, versão e Storage"
  - id: res-supabase
    resource: "/raw/resultados/testes_rls_supabase.txt"
    title: "Resultado dos testes SQL no projeto Supabase"
---

# Gatilho

Depois de alterar qualquer política, função ou tabela, ou antes de apresentar o projeto.

# Passos

1. No SQL Editor, rode os scripts 01 a 05 em ordem, se ainda não estiverem aplicados.[^readme]
2. Rode o arquivo de testes; ele cria o esquema `testes` e a função `testes.rodar()`.[^sql-testes]
3. Execute `SELECT * FROM testes.rodar();` e confira a linha TOTAL.[^sql-testes]
4. O resultado esperado é 46 de 46.[^res-supabase] Os testes desfazem tudo no fim; nenhum dado de teste fica no banco.[^sql-testes]

Por que funciona: [testar RLS trocando de role](../conceitos/testar-rls-trocando-de-role.md).

[^readme]: README do repositório lf-joias-supabase
[^sql-testes]: Testes automáticos de RLS, venda, versão e Storage
[^res-supabase]: Resultado dos testes SQL no projeto Supabase
