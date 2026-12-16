---
type: "Consulta"
title: "Relacional ou documentos para o LF Joias?"
description: "Resposta arquivada: comparação entre o PostgreSQL com RLS e o MongoDB para o mesmo domínio."
tags: ["mongodb", "postgresql", "modelagem"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: sql-rls-v2
    resource: "/raw/sql/03_rls_por_comando.sql"
    title: "Script 03: políticas por comando"
  - id: mongo-operacoes
    resource: "/raw/mongo/03_operacoes.js"
    title: "MongoDB: consultas, venda e bloqueio otimista"
  - id: sql-transacoes
    resource: "/raw/sql/04_transacoes_e_versao.sql"
    title: "Script 04: venda transacional e versão"
  - id: mongo-colecoes
    resource: "/raw/mongo/01_colecoes.js"
    title: "MongoDB: coleções, validação e índices"
  - id: sql-esquema
    resource: "/raw/sql/01_schema_e_dados.sql"
    title: "Script 01: esquema e dados de exemplo"
---

**Pergunta:** qual modelo serve melhor à joalheria?

| Aspecto | PostgreSQL (Supabase) | MongoDB |
|---|---|---|
| Isolamento entre clientes | no banco, por [RLS](../conceitos/row-level-security.md)[^sql-rls-v2] | na aplicação, filtro por cliente[^mongo-operacoes] |
| Venda de vários itens | uma transação[^sql-transacoes] | baixas atômicas por documento e [compensação](../conceitos/compensacao.md)[^mongo-operacoes] |
| Ler um pedido completo | junção de pedido, itens e produtos | um documento[^mongo-colecoes] |
| Preço histórico | `precoUnitario` em ItensPedido[^sql-esquema] | cópia no item embutido[^mongo-colecoes] |

**Resposta:** para isolamento entre clientes e venda com estoque, o relacional com RLS dá garantias mais fortes; para ler um pedido inteiro de uma vez, o documento é mais direto.

[^sql-rls-v2]: Script 03: políticas por comando
[^mongo-operacoes]: MongoDB: consultas, venda e bloqueio otimista
[^sql-transacoes]: Script 04: venda transacional e versão
[^mongo-colecoes]: MongoDB: coleções, validação e índices
[^sql-esquema]: Script 01: esquema e dados de exemplo
