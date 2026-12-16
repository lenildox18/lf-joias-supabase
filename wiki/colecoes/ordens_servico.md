---
type: "Coleção MongoDB"
title: "ordens_servico"
description: "Ordens de serviço da banca com cópia do serviço contratado."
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

Equivale a [OrdemServico](../tabelas/ordemservico.md) no modelo relacional.[^mongo-colecoes]


# Estrutura

`clienteId` referencia o cliente; `servico` copia id, nome e preço base; `natureza` só aceita Reparo ou Encomenda; `status` só aceita as seis etapas da banca; `versao` serve ao [bloqueio otimista](../conceitos/bloqueio-otimista.md).[^mongo-colecoes]

O teste 11 confirma que uma natureza inválida é recusada com erro 121.[^res-mongo]

[^mongo-colecoes]: MongoDB: coleções, validação e índices
[^res-mongo]: Resultado dos testes do MongoDB
