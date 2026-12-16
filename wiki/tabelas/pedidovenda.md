---
type: "Tabela PostgreSQL"
title: "PedidoVenda"
description: "Cabeçalho de uma compra de produtos por um cliente."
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

Cabeçalho de uma compra de produtos por um cliente.[^sql-esquema]

Alterações posteriores (RLS, colunas ou restrições): [^sql-rls-v1] [^sql-transacoes]

# Schema

| Coluna | Tipo | Obrigatória | Padrão |
|---|---|---|---|
| `idpedido` | integer | sim |  |
| `datapedido` | timestamp without time zone | não | `CURRENT_TIMESTAMP` |
| `valortotal` | numeric(10,2) | não |  |
| `status` | character varying(20) | não | `'Pendente'::character varying` |
| `idcliente` | integer | sim |  |

# Restrições

- `pedidovenda_pkey`: `PRIMARY KEY (idpedido)`
- `fk_pedido_cliente`: `FOREIGN KEY (idcliente) REFERENCES cliente(idcliente)`
- `ck_pedido_status`: `CHECK (((status)::text = ANY ((ARRAY['Pendente'::character varying, 'Pago'::character varying, 'Cancelado'::character varying])::text[])))`

# Políticas de RLS

| Política | Comando | Para | USING | WITH CHECK |
|---|---|---|---|---|
| `pedidovenda_admin` | ALL | authenticated | `( SELECT is_admin() AS is_admin)` | `( SELECT is_admin() AS is_admin)` |
| `pedidovenda_select` | SELECT | authenticated | `(( SELECT is_admin() AS is_admin) OR is_owner_cliente(idcliente))` |  |

Políticas criadas em: [^sql-rls-v2]

Relacionadas: [registrar_venda](../funcoes/registrar_venda.md), [pedidos no MongoDB](../colecoes/pedidos.md).

[^sql-esquema]: Script 01: esquema e dados de exemplo
[^sql-rls-v1]: Script 02: RLS, primeira versão (FOR ALL)
[^sql-transacoes]: Script 04: venda transacional e versão
[^sql-rls-v2]: Script 03: políticas por comando
