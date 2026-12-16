---
type: "Conceito"
title: "Compensação"
description: "Desfazer à mão, na aplicação, as operações já feitas quando um passo seguinte falha."
tags: ["mongodb", "transacoes"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: mongo-atomicidade
    resource: "https://www.mongodb.com/docs/manual/core/write-operations-atomicity/"
    title: "MongoDB: Atomicity and Transactions"
  - id: mongo-operacoes
    resource: "/raw/mongo/03_operacoes.js"
    title: "MongoDB: consultas, venda e bloqueio otimista"
  - id: res-mongo
    resource: "/raw/resultados/testes_mongo.txt"
    title: "Resultado dos testes do MongoDB"
---

No MongoDB, uma escrita num único documento é atômica; uma operação que altera vários documentos não é atômica como um todo, a menos que use transação.[^mongo-atomicidade]

# No LF Joias

A venda no MongoDB baixa o estoque produto a produto com `findOneAndUpdate` (filtro `estoque >= quantidade` e `$inc` negativo na mesma operação). Se algum item falhar, as baixas já feitas são devolvidas.[^mongo-operacoes] O teste 6 mostra a venda recusada com o estoque do primeiro item devolvido.[^res-mongo]

**Ponto fraco:** se a aplicação cair entre a baixa e a gravação do pedido, ninguém devolve o estoque.[^mongo-operacoes] No PostgreSQL a mesma venda é uma transação, em [registrar_venda](../funcoes/registrar_venda.md). Veja [ACID](acid.md).

[^mongo-atomicidade]: MongoDB: Atomicity and Transactions
[^mongo-operacoes]: MongoDB: consultas, venda e bloqueio otimista
[^res-mongo]: Resultado dos testes do MongoDB
