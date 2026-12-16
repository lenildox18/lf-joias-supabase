---
titulo: PedidoVenda
tipo: tabela
fontes: [sql/01_schema_e_dados.sql, sql/03_rls_por_comando.sql]
processo: llm-wiki
---

# PedidoVenda

Cabeçalho de uma compra de produtos por um cliente. [^esquema]

## Colunas

| Coluna | Tipo | Obrigatória | Padrão |
|---|---|---|---|
| `idpedido` | integer | sim |  |
| `datapedido` | timestamp without time zone | não | `CURRENT_TIMESTAMP` |
| `valortotal` | numeric(10,2) | não |  |
| `status` | character varying(20) | não | `'Pendente'::character varying` |
| `idcliente` | integer | sim |  |

## Restrições

- `pedidovenda_pkey`: `PRIMARY KEY (idpedido)`
- `fk_pedido_cliente`: `FOREIGN KEY (idcliente) REFERENCES cliente(idcliente)`
- `ck_pedido_status`: `CHECK (((status)::text = ANY ((ARRAY['Pendente'::character varying, 'Pago'::character varying, 'Cancelado'::character varying])::text[])))`

## Políticas de RLS

| Política | Comando | Para | USING | WITH CHECK |
|---|---|---|---|---|
| `pedidovenda_admin` | ALL | authenticated | `( SELECT is_admin() AS is_admin)` | `( SELECT is_admin() AS is_admin)` |
| `pedidovenda_select` | SELECT | authenticated | `(( SELECT is_admin() AS is_admin) OR is_owner_cliente(idcliente))` |  |

Políticas da mesma tabela se somam (OR): basta uma liberar a linha. [^politicas]

## Veja também

- [Row Level Security](../conceitos/row-level-security.md)
- [ACID e bloqueio otimista](../conceitos/acid-e-bloqueio-otimista.md)

[^esquema]: `sql/01_schema_e_dados.sql`
[^politicas]: `sql/03_rls_por_comando.sql`
