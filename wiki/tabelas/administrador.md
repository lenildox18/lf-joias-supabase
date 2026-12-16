---
titulo: Administrador
tipo: tabela
fontes: [sql/02_rls_e_policies.sql]
processo: llm-wiki
---

# Administrador

UUIDs dos usuários da loja com acesso total. [^esquema]

## Colunas

| Coluna | Tipo | Obrigatória | Padrão |
|---|---|---|---|
| `idusuario` | uuid | sim |  |

## Restrições

- `administrador_pkey`: `PRIMARY KEY (idusuario)`
- `administrador_idusuario_fkey`: `FOREIGN KEY (idusuario) REFERENCES auth.users(id)`

## Políticas de RLS

Nenhuma política. Com RLS ligado e sem política, nenhum usuário da API lê ou altera esta tabela; só quem acessa o banco direto (SQL Editor) consegue. [^politicas]

## Veja também

- [Row Level Security](../conceitos/row-level-security.md)

[^esquema]: `sql/02_rls_e_policies.sql`
[^politicas]: `sql/02_rls_e_policies.sql`
