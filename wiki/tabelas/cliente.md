---
titulo: Cliente
tipo: tabela
fontes: [sql/01_schema_e_dados.sql, sql/03_rls_por_comando.sql]
processo: llm-wiki
---

# Cliente

Cadastro único de clientes (CPF), usado no varejo e na banca. [^esquema]

## Colunas

| Coluna | Tipo | Obrigatória | Padrão |
|---|---|---|---|
| `idcliente` | integer | sim |  |
| `nome` | character varying(100) | sim |  |
| `cpf` | character varying(14) | sim |  |
| `email` | character varying(100) | não |  |
| `telefone` | character varying(20) | sim |  |
| `endereco` | character varying(255) | não |  |
| `user_id` | uuid | não |  |

## Restrições

- `cliente_cpf_key`: `UNIQUE (cpf)`
- `cliente_user_id_key`: `UNIQUE (user_id)`
- `cliente_pkey`: `PRIMARY KEY (idcliente)`
- `cliente_user_id_fkey`: `FOREIGN KEY (user_id) REFERENCES auth.users(id)`

## Políticas de RLS

| Política | Comando | Para | USING | WITH CHECK |
|---|---|---|---|---|
| `cliente_delete` | DELETE | authenticated | `( SELECT is_admin() AS is_admin)` |  |
| `cliente_insert` | INSERT | authenticated |  | `(( SELECT is_admin() AS is_admin) OR (user_id = ( SELECT auth.uid() AS uid)))` |
| `cliente_select` | SELECT | authenticated | `(( SELECT is_admin() AS is_admin) OR (user_id = ( SELECT auth.uid() AS uid)))` |  |
| `cliente_update` | UPDATE | authenticated | `(( SELECT is_admin() AS is_admin) OR (user_id = ( SELECT auth.uid() AS uid)))` | `(( SELECT is_admin() AS is_admin) OR (user_id = ( SELECT auth.uid() AS uid)))` |

Políticas da mesma tabela se somam (OR): basta uma liberar a linha. [^politicas]

## Veja também

- [Row Level Security](../conceitos/row-level-security.md)

[^esquema]: `sql/01_schema_e_dados.sql`
[^politicas]: `sql/03_rls_por_comando.sql`
