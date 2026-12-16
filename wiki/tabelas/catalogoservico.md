---
titulo: CatalogoServico
tipo: tabela
fontes: [sql/01_schema_e_dados.sql, sql/03_rls_por_comando.sql]
processo: llm-wiki
---

# CatalogoServico

Serviços padronizados da banca, com preço de referência e prazo. [^esquema]

## Colunas

| Coluna | Tipo | Obrigatória | Padrão |
|---|---|---|---|
| `idtiposervico` | integer | sim |  |
| `nomeservico` | character varying(50) | sim |  |
| `precobase` | numeric(10,2) | não |  |
| `prazomediodias` | integer | não |  |

## Restrições

- `catalogoservico_pkey`: `PRIMARY KEY (idtiposervico)`

## Políticas de RLS

| Política | Comando | Para | USING | WITH CHECK |
|---|---|---|---|---|
| `catalogoservico_admin` | ALL | authenticated | `( SELECT is_admin() AS is_admin)` | `( SELECT is_admin() AS is_admin)` |
| `catalogoservico_leitura` | SELECT | authenticated | `true` |  |

Políticas da mesma tabela se somam (OR): basta uma liberar a linha. [^politicas]

## Veja também

- [Row Level Security](../conceitos/row-level-security.md)
- [Cache-aside](../conceitos/cache-aside.md)

[^esquema]: `sql/01_schema_e_dados.sql`
[^politicas]: `sql/03_rls_por_comando.sql`
