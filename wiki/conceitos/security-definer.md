---
type: "Conceito"
title: "SECURITY DEFINER"
description: "Função que roda com os privilégios do dono, usada pelas políticas para consultar tabelas protegidas."
tags: ["postgresql", "funcoes", "seguranca"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: pg-funcao
    resource: "https://www.postgresql.org/docs/current/sql-createfunction.html"
    title: "PostgreSQL: CREATE FUNCTION"
  - id: sql-rls-v1
    resource: "/raw/sql/02_rls_e_policies.sql"
    title: "Script 02: RLS, primeira versão (FOR ALL)"
  - id: sql-rls-v2
    resource: "/raw/sql/03_rls_por_comando.sql"
    title: "Script 03: políticas por comando"
  - id: explicacao
    resource: "/raw/docs/EXPLICACAO-POLITICAS.md"
    title: "Explicação das políticas de RLS"
  - id: sql-transacoes
    resource: "/raw/sql/04_transacoes_e_versao.sql"
    title: "Script 04: venda transacional e versão"
---

Uma função `SECURITY DEFINER` executa com os privilégios do usuário que a criou, e não de quem a chama. A documentação do PostgreSQL recomenda fixar o `search_path` dessas funções para que um usuário não consiga criar objetos que mudem o comportamento delas.[^pg-funcao]

# No LF Joias

As funções [is_admin](../funcoes/is_admin.md), [is_owner_cliente](../funcoes/is_owner_cliente.md), [is_owner_pedido](../funcoes/is_owner_pedido.md) e [is_owner_os](../funcoes/is_owner_os.md) usam `SECURITY DEFINER` e `SET search_path = public`.[^sql-rls-v1][^sql-rls-v2] Assim `is_admin` consegue ler a tabela [Administrador](../tabelas/administrador.md), que não tem política. `is_owner_pedido` existe porque [ItensPedido](../tabelas/itenspedido.md) não tem a coluna do cliente.[^explicacao]

A função de venda [registrar_venda](../funcoes/registrar_venda.md) também é `SECURITY DEFINER`, mas sempre usa o cliente do usuário logado; só o administrador escolhe outro cliente.[^sql-transacoes]

[^pg-funcao]: PostgreSQL: CREATE FUNCTION
[^sql-rls-v1]: Script 02: RLS, primeira versão (FOR ALL)
[^sql-rls-v2]: Script 03: políticas por comando
[^explicacao]: Explicação das políticas de RLS
[^sql-transacoes]: Script 04: venda transacional e versão
