---
type: "Coleção MongoDB"
title: "clientes"
description: "Clientes da loja, com CPF de índice único."
tags: ["mongodb"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: mongo-colecoes
    resource: "/raw/mongo/01_colecoes.js"
    title: "MongoDB: coleções, validação e índices"
  - id: res-mongo
    resource: "/raw/resultados/testes_mongo.txt"
    title: "Resultado dos testes do MongoDB"
---

Equivale a [Cliente](../tabelas/cliente.md) no modelo relacional.[^mongo-colecoes]


# Validação

Campos obrigatórios `_id`, `nome`, `cpf` e `telefone`; o CPF precisa seguir o formato `000.000.000-00`. Índice `cpf_unico`.[^mongo-colecoes]

O teste 1 confirma que um CPF repetido é recusado com erro 11000.[^res-mongo]

[^mongo-colecoes]: MongoDB: coleções, validação e índices
[^res-mongo]: Resultado dos testes do MongoDB
