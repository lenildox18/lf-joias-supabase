---
type: "Conceito"
title: "Bloqueio otimista"
description: "Evitar a atualização perdida conferindo, na hora de salvar, se a versão lida ainda é a do banco."
tags: ["concorrencia"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: sql-transacoes
    resource: "/raw/sql/04_transacoes_e_versao.sql"
    title: "Script 04: venda transacional e versão"
  - id: pg-bloqueio
    resource: "https://www.postgresql.org/docs/current/explicit-locking.html"
    title: "PostgreSQL: Explicit Locking"
  - id: res-supabase
    resource: "/raw/resultados/testes_rls_supabase.txt"
    title: "Resultado dos testes SQL no projeto Supabase"
  - id: mongo-operacoes
    resource: "/raw/mongo/03_operacoes.js"
    title: "MongoDB: consultas, venda e bloqueio otimista"
  - id: res-mongo
    resource: "/raw/resultados/testes_mongo.txt"
    title: "Resultado dos testes do MongoDB"
  - id: api-catalogo
    resource: "/raw/api/src/main/java/br/edu/ifpb/lfjoias/catalogo/CatalogoService.java"
    title: "CatalogoService: cache-aside do catálogo"
---

Atualização perdida: duas pessoas abrem o mesmo registro e a segunda a salvar apaga a mudança da primeira. Com bloqueio otimista, cada registro tem uma versão; a gravação só acontece se a versão ainda for a que foi lida.[^sql-transacoes]

A alternativa pessimista é `SELECT ... FOR UPDATE`, que trava as linhas até o fim da transação.[^pg-bloqueio] Para uma tela aberta por minutos, isso manteria a linha e uma conexão presas.

# No LF Joias

- **PostgreSQL:** coluna `versao` em [OrdemServico](../tabelas/ordemservico.md) e [Produto](../tabelas/produto.md), somada a cada UPDATE pelo gatilho [incrementar_versao](../funcoes/incrementar_versao.md); [atualizar_os](../funcoes/atualizar_os.md) devolve o erro 40001 quando a versão mudou.[^sql-transacoes] Testes 32 a 34.[^res-supabase]
- **MongoDB:** `atualizarOS` filtra por `versao` e usa `$inc`.[^mongo-operacoes] Testes 9 e 10.[^res-mongo]
- **API:** `PUT /produtos/{id}` com versão antiga devolve 409.[^api-catalogo]

[^sql-transacoes]: Script 04: venda transacional e versão
[^pg-bloqueio]: PostgreSQL: Explicit Locking
[^res-supabase]: Resultado dos testes SQL no projeto Supabase
[^mongo-operacoes]: MongoDB: consultas, venda e bloqueio otimista
[^res-mongo]: Resultado dos testes do MongoDB
[^api-catalogo]: CatalogoService: cache-aside do catálogo
