---
titulo: ItensPedido
tipo: tabela
fontes: [sql/01_schema_e_dados.sql, sql/03_rls_por_comando.sql]
processo: llm-wiki
---

# ItensPedido

Cada produto e quantidade dentro de um pedido de venda. [^esquema]

## Colunas

| Coluna | Tipo | Obrigatória | Padrão |
|---|---|---|---|
| `iditem` | integer | sim |  |
| `quantidade` | integer | sim |  |
| `precounitario` | numeric(10,2) | sim |  |
| `idpedido` | integer | sim |  |
| `idproduto` | integer | sim |  |

## Restrições

- `itenspedido_pkey`: `PRIMARY KEY (iditem)`
- `fk_itens_pedido`: `FOREIGN KEY (idpedido) REFERENCES pedidovenda(idpedido)`
- `fk_itens_produto`: `FOREIGN KEY (idproduto) REFERENCES produto(idproduto)`
- `ck_itens_quantidade`: `CHECK ((quantidade > 0))`

## Políticas de RLS

| Política | Comando | Para | USING | WITH CHECK |
|---|---|---|---|---|
| `itenspedido_admin` | ALL | authenticated | `( SELECT is_admin() AS is_admin)` | `( SELECT is_admin() AS is_admin)` |
| `itenspedido_select` | SELECT | authenticated | `(( SELECT is_admin() AS is_admin) OR is_owner_pedido(idpedido))` |  |

Políticas da mesma tabela se somam (OR): basta uma liberar a linha. [^politicas]

## Veja também

- [Row Level Security](../conceitos/row-level-security.md)
- [ACID e bloqueio otimista](../conceitos/acid-e-bloqueio-otimista.md)

[^esquema]: `sql/01_schema_e_dados.sql`
[^politicas]: `sql/03_rls_por_comando.sql`
