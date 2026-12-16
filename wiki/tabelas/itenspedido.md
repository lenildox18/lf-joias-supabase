---
type: "Tabela PostgreSQL"
title: "ItensPedido"
description: "Cada produto, quantidade e preço dentro de um pedido de venda."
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

Cada produto, quantidade e preço dentro de um pedido de venda.[^sql-esquema]

Alterações posteriores (RLS, colunas ou restrições): [^sql-rls-v1] [^sql-transacoes]

# Schema

| Coluna | Tipo | Obrigatória | Padrão |
|---|---|---|---|
| `iditem` | integer | sim |  |
| `quantidade` | integer | sim |  |
| `precounitario` | numeric(10,2) | sim |  |
| `idpedido` | integer | sim |  |
| `idproduto` | integer | sim |  |

# Restrições

- `itenspedido_pkey`: `PRIMARY KEY (iditem)`
- `fk_itens_pedido`: `FOREIGN KEY (idpedido) REFERENCES pedidovenda(idpedido)`
- `fk_itens_produto`: `FOREIGN KEY (idproduto) REFERENCES produto(idproduto)`
- `ck_itens_quantidade`: `CHECK ((quantidade > 0))`

# Políticas de RLS

| Política | Comando | Para | USING | WITH CHECK |
|---|---|---|---|---|
| `itenspedido_admin` | ALL | authenticated | `( SELECT is_admin() AS is_admin)` | `( SELECT is_admin() AS is_admin)` |
| `itenspedido_select` | SELECT | authenticated | `(( SELECT is_admin() AS is_admin) OR is_owner_pedido(idpedido))` |  |

Políticas criadas em: [^sql-rls-v2]

Relacionadas: [is_owner_pedido](../funcoes/is_owner_pedido.md), [pedidos no MongoDB](../colecoes/pedidos.md).

[^sql-esquema]: Script 01: esquema e dados de exemplo
[^sql-rls-v1]: Script 02: RLS, primeira versão (FOR ALL)
[^sql-transacoes]: Script 04: venda transacional e versão
[^sql-rls-v2]: Script 03: políticas por comando
