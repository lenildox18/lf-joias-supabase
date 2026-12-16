---
type: "Laboratório"
title: "Laboratório 1: Row Level Security no Supabase"
description: "Controle de acesso por linha no PostgreSQL do Supabase, aplicado ao LF Joias."
tags: ["rls", "supabase", "seguranca"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: minimundo
    resource: "/raw/docs/MINIMUNDO.md"
    title: "Minimundo do LF Joias"
  - id: sql-rls-v1
    resource: "/raw/sql/02_rls_e_policies.sql"
    title: "Script 02: RLS, primeira versão (FOR ALL)"
  - id: sql-rls-v2
    resource: "/raw/sql/03_rls_por_comando.sql"
    title: "Script 03: políticas por comando"
  - id: sql-testes
    resource: "/raw/tests/testes_rls.sql"
    title: "Testes automáticos de RLS, venda, versão e Storage"
  - id: res-supabase
    resource: "/raw/resultados/testes_rls_supabase.txt"
    title: "Resultado dos testes SQL no projeto Supabase"
  - id: res-antigas
    resource: "/raw/resultados/testes_rls_politicas_antigas.txt"
    title: "Resultado dos testes SQL contra a primeira versão das políticas"
---

O laboratório leva para o banco a regra de que cada cliente só acessa os próprios pedidos e ordens de serviço, enquanto o administrador da loja acessa tudo (regras 6 e 7 do minimundo).[^minimundo]

# Conceitos

- [Row Level Security](../conceitos/row-level-security.md): o filtro por linha aplicado pelo próprio PostgreSQL.
- [USING e WITH CHECK](../conceitos/using-e-with-check.md): qual linha o comando alcança e qual linha pode ser gravada.
- [SECURITY DEFINER](../conceitos/security-definer.md): funções auxiliares que as políticas usam.
- [GRANT e RLS](../conceitos/grant-e-rls.md): permissão na tabela e filtro nas linhas.
- [Testar RLS trocando de role](../conceitos/testar-rls-trocando-de-role.md): por que o teste não pode rodar como dono da tabela.

# O que foi feito no LF Joias

1. Primeira versão: uma política `FOR ALL` por tabela, com a fórmula "é admin ou é dono".[^sql-rls-v1]
2. Revisão: políticas separadas por comando. O cliente só lê os próprios pedidos e compra pela função [registrar_venda](../funcoes/registrar_venda.md); abre ordem de serviço apenas como solicitação; o catálogo passou a exigir login.[^sql-rls-v2]
3. Testes automáticos que entram como visitante, dois clientes e administrador.[^sql-testes]

As tabelas protegidas estão em [tabelas](../tabelas/index.md).

# Resultado

- Projeto Supabase, 2026-12-16: 46 de 46 testes OK.[^res-supabase]
- Os mesmos testes contra a primeira versão: 38 de 46, com 8 falhas.[^res-antigas] Veja [o que os testes acharam](../consultas/o-que-os-testes-acharam-na-primeira-versao.md).

Como repetir: [rodar os testes de RLS](../playbooks/rodar-testes-rls.md).

[^minimundo]: Minimundo do LF Joias
[^sql-rls-v1]: Script 02: RLS, primeira versão (FOR ALL)
[^sql-rls-v2]: Script 03: políticas por comando
[^sql-testes]: Testes automáticos de RLS, venda, versão e Storage
[^res-supabase]: Resultado dos testes SQL no projeto Supabase
[^res-antigas]: Resultado dos testes SQL contra a primeira versão das políticas
