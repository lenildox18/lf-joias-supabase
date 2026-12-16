---
titulo: Produto
tipo: tabela
fontes: [sql/01_schema_e_dados.sql, sql/03_rls_por_comando.sql]
processo: llm-wiki
---

# Produto

Peças prontas à venda no varejo, com estoque. [^esquema]

## Colunas

| Coluna | Tipo | Obrigatória | Padrão |
|---|---|---|---|
| `idproduto` | integer | sim |  |
| `nome` | character varying(100) | sim |  |
| `metal` | character varying(50) | não |  |
| `tipo` | character varying(50) | não |  |
| `precovenda` | numeric(10,2) | sim |  |
| `estoque` | integer | sim | `0` |
| `versao` | integer | sim | `1` |

## Restrições

- `produto_pkey`: `PRIMARY KEY (idproduto)`
- `ck_produto_estoque`: `CHECK ((estoque >= 0))`
- `ck_produto_preco`: `CHECK ((precovenda >= (0)::numeric))`

## Políticas de RLS

| Política | Comando | Para | USING | WITH CHECK |
|---|---|---|---|---|
| `produto_admin` | ALL | authenticated | `( SELECT is_admin() AS is_admin)` | `( SELECT is_admin() AS is_admin)` |
| `produto_leitura` | SELECT | authenticated | `true` |  |

Políticas da mesma tabela se somam (OR): basta uma liberar a linha. [^politicas]

## Veja também

- [Row Level Security](../conceitos/row-level-security.md)
- [ACID e bloqueio otimista](../conceitos/acid-e-bloqueio-otimista.md)
- [Cache-aside](../conceitos/cache-aside.md)

[^esquema]: `sql/01_schema_e_dados.sql`
[^politicas]: `sql/03_rls_por_comando.sql`
