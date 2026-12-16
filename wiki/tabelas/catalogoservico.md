---
type: "Tabela PostgreSQL"
title: "CatalogoServico"
description: "Serviços padronizados da banca, com preço de referência e prazo."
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

Serviços padronizados da banca, com preço de referência e prazo.[^sql-esquema]

Alterações posteriores (RLS, colunas ou restrições): [^sql-rls-v1]

# Schema

| Coluna | Tipo | Obrigatória | Padrão |
|---|---|---|---|
| `idtiposervico` | integer | sim |  |
| `nomeservico` | character varying(50) | sim |  |
| `precobase` | numeric(10,2) | não |  |
| `prazomediodias` | integer | não |  |

# Restrições

- `catalogoservico_pkey`: `PRIMARY KEY (idtiposervico)`

# Políticas de RLS

| Política | Comando | Para | USING | WITH CHECK |
|---|---|---|---|---|
| `catalogoservico_admin` | ALL | authenticated | `( SELECT is_admin() AS is_admin)` | `( SELECT is_admin() AS is_admin)` |
| `catalogoservico_leitura` | SELECT | authenticated | `true` |  |

Políticas criadas em: [^sql-rls-v2]

Relacionadas: [cache-aside](../conceitos/cache-aside.md), [servicos no MongoDB](../colecoes/servicos.md).

[^sql-esquema]: Script 01: esquema e dados de exemplo
[^sql-rls-v1]: Script 02: RLS, primeira versão (FOR ALL)
[^sql-rls-v2]: Script 03: políticas por comando
