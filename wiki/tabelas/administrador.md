---
type: "Tabela PostgreSQL"
title: "Administrador"
description: "UUIDs dos usuários da loja com acesso total; sem política de RLS."
tags: ["postgresql", "tabela"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: sql-rls-v1
    resource: "/raw/sql/02_rls_e_policies.sql"
    title: "Script 02: RLS, primeira versão (FOR ALL)"
---

UUIDs dos usuários da loja com acesso total; sem política de RLS.[^sql-rls-v1]

# Schema

| Coluna | Tipo | Obrigatória | Padrão |
|---|---|---|---|
| `idusuario` | uuid | sim |  |

# Restrições

- `administrador_pkey`: `PRIMARY KEY (idusuario)`
- `administrador_idusuario_fkey`: `FOREIGN KEY (idusuario) REFERENCES auth.users(id)`

# Políticas de RLS

Nenhuma política. Com RLS ligado e sem política, vale a negação padrão: nenhum usuário da API lê ou altera a tabela.[^sql-rls-v1]

Relacionadas: [is_admin](../funcoes/is_admin.md), [Row Level Security](../conceitos/row-level-security.md).

[^sql-rls-v1]: Script 02: RLS, primeira versão (FOR ALL)
