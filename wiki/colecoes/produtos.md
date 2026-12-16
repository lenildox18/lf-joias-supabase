---
type: "Coleção MongoDB"
title: "produtos"
description: "Peças à venda, com estoque que não pode ficar negativo."
tags: ["mongodb"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: mongo-colecoes
    resource: "/raw/mongo/01_colecoes.js"
    title: "MongoDB: coleções, validação e índices"
  - id: mongo-operacoes
    resource: "/raw/mongo/03_operacoes.js"
    title: "MongoDB: consultas, venda e bloqueio otimista"
  - id: res-mongo
    resource: "/raw/resultados/testes_mongo.txt"
    title: "Resultado dos testes do MongoDB"
---

Equivale a [Produto](../tabelas/produto.md) no modelo relacional.[^mongo-colecoes]


# Validação

`precoVenda` em Decimal128, `estoque` inteiro com mínimo 0 e `versao` inteiro. Índice por `tipo` e `metal` para a vitrine.[^mongo-colecoes]

A venda baixa o estoque com filtro `estoque >= quantidade` e `$inc` na mesma operação ([compensação](../conceitos/compensacao.md)).[^mongo-operacoes] O teste 12 confirma que estoque negativo é recusado pela validação.[^res-mongo]

[^mongo-colecoes]: MongoDB: coleções, validação e índices
[^mongo-operacoes]: MongoDB: consultas, venda e bloqueio otimista
[^res-mongo]: Resultado dos testes do MongoDB
