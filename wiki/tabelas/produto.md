---
type: "Tabela PostgreSQL"
title: "Produto"
description: "Peças prontas à venda no varejo, com estoque e versão."
tags: ["postgresql", "tabela"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: sql-esquema
    resource: "/raw/sql/01_schema_e_dados.sql"
    title: "Script 01: esquema e dados de exemplo"
  - id: sql-rls-v1
    resource: "/raw/sql/02_rls_e_policies.sql"
    title: "Script 02: RLS, primeira versão (FOR ALL)"
  - id: sql-transacoes
    resource: "/raw/sql/04_transacoes_e_versao.sql"
    title: "Script 04: venda transacional e versão"
  - id: sql-rls-v2
    resource: "/raw/sql/03_rls_por_comando.sql"
    title: "Script 03: políticas por comando"
---

Peças prontas à venda no varejo, com estoque e versão.[^sql-esquema]

Alterações posteriores (RLS, colunas ou restrições): [^sql-rls-v1] [^sql-transacoes]

# Schema

| Coluna | Tipo | Obrigatória | Padrão |
|---|---|---|---|
| `idproduto` | integer | sim |  |
| `nome` | character varying(100) | sim |  |
| `metal` | character varying(50) | não |  |
| `tipo` | character varying(50) | não |  |
| `precovenda` | numeric(10,2) | sim |  |
| `estoque` | integer | sim | `0` |
| `versao` | integer | sim | `1` |

# Restrições

- `produto_pkey`: `PRIMARY KEY (idproduto)`
- `ck_produto_estoque`: `CHECK ((estoque >= 0))`
- `ck_produto_preco`: `CHECK ((precovenda >= (0)::numeric))`

# Políticas de RLS

| Política | Comando | Para | USING | WITH CHECK |
|---|---|---|---|---|
| `produto_admin` | ALL | authenticated | `( SELECT is_admin() AS is_admin)` | `( SELECT is_admin() AS is_admin)` |
| `produto_leitura` | SELECT | authenticated | `true` |  |

Políticas criadas em: [^sql-rls-v2]

Relacionadas: [ACID](../conceitos/acid.md), [cache-aside](../conceitos/cache-aside.md), [produtos no MongoDB](../colecoes/produtos.md).

[^sql-esquema]: Script 01: esquema e dados de exemplo
[^sql-rls-v1]: Script 02: RLS, primeira versão (FOR ALL)
[^sql-transacoes]: Script 04: venda transacional e versão
[^sql-rls-v2]: Script 03: políticas por comando
