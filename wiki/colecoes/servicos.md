---
type: "Coleção MongoDB"
title: "servicos"
description: "Catálogo de serviços da banca com preço base e prazo."
tags: ["mongodb"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: mongo-colecoes
    resource: "/raw/mongo/01_colecoes.js"
    title: "MongoDB: coleções, validação e índices"
---

Equivale a [CatalogoServico](../tabelas/catalogoservico.md) no modelo relacional.[^mongo-colecoes]


# Validação

`nomeServico` obrigatório, `precoBase` em Decimal128 e `prazoMedioDias` inteiro não negativo.[^mongo-colecoes]

[^mongo-colecoes]: MongoDB: coleções, validação e índices
