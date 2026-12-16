---
type: "Tabela PostgreSQL"
title: "Cliente"
description: "Cadastro único de clientes por CPF, usado no varejo e na banca."
tags: ["postgresql", "tabela"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: sql-esquema
    resource: "/raw/sql/01_schema_e_dados.sql"
    title: "Script 01: esquema e dados de exemplo"
  - id: sql-rls-v1
    resource: "/raw/sql/02_rls_e_policies.sql"
    title: "Script 02: RLS, primeira versão (FOR ALL)"
  - id: sql-rls-v2
    resource: "/raw/sql/03_rls_por_comando.sql"
    title: "Script 03: políticas por comando"
---

Cadastro único de clientes por CPF, usado no varejo e na banca.[^sql-esquema]

Alterações posteriores (RLS, colunas ou restrições): [^sql-rls-v1]

# Schema

| Coluna | Tipo | Obrigatória | Padrão |
|---|---|---|---|
| `idcliente` | integer | sim |  |
| `nome` | character varying(100) | sim |  |
| `cpf` | character varying(14) | sim |  |
| `email` | character varying(100) | não |  |
| `telefone` | character varying(20) | sim |  |
| `endereco` | character varying(255) | não |  |
| `user_id` | uuid | não |  |

# Restrições

- `cliente_cpf_key`: `UNIQUE (cpf)`
- `cliente_user_id_key`: `UNIQUE (user_id)`
- `cliente_pkey`: `PRIMARY KEY (idcliente)`
- `cliente_user_id_fkey`: `FOREIGN KEY (user_id) REFERENCES auth.users(id)`

# Políticas de RLS

| Política | Comando | Para | USING | WITH CHECK |
|---|---|---|---|---|
| `cliente_delete` | DELETE | authenticated | `( SELECT is_admin() AS is_admin)` |  |
| `cliente_insert` | INSERT | authenticated |  | `(( SELECT is_admin() AS is_admin) OR (user_id = ( SELECT auth.uid() AS uid)))` |
| `cliente_select` | SELECT | authenticated | `(( SELECT is_admin() AS is_admin) OR (user_id = ( SELECT auth.uid() AS uid)))` |  |
| `cliente_update` | UPDATE | authenticated | `(( SELECT is_admin() AS is_admin) OR (user_id = ( SELECT auth.uid() AS uid)))` | `(( SELECT is_admin() AS is_admin) OR (user_id = ( SELECT auth.uid() AS uid)))` |

Políticas criadas em: [^sql-rls-v2]

Relacionadas: [Row Level Security](../conceitos/row-level-security.md), [clientes no MongoDB](../colecoes/clientes.md).

[^sql-esquema]: Script 01: esquema e dados de exemplo
[^sql-rls-v1]: Script 02: RLS, primeira versão (FOR ALL)
[^sql-rls-v2]: Script 03: políticas por comando
