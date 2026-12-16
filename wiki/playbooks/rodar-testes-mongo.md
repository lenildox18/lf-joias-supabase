---
type: "Playbook"
title: "Rodar os testes do MongoDB"
description: "Como recriar o banco lfjoias e conferir as 13 regras do modelo de documentos."
tags: ["testes", "mongodb"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: mongo-readme
    resource: "/raw/mongo/README.md"
    title: "README do laboratório de MongoDB"
  - id: mongo-testes
    resource: "/raw/mongo/04_testes.js"
    title: "MongoDB: testes"
  - id: res-mongo
    resource: "/raw/resultados/testes_mongo.txt"
    title: "Resultado dos testes do MongoDB"
---

# Gatilho

Depois de alterar as coleções, os dados ou as operações do MongoDB.

# Passos

1. Tenha um MongoDB (local, Docker ou Atlas) e o `mongosh`.[^mongo-readme]
2. Na raiz do repositório, rode `mongosh "mongodb://localhost:27017/lfjoias" mongo/04_testes.js`.[^mongo-readme]
3. O script recria o banco e mostra OK ou FALHOU para cada regra; o esperado é 13 de 13.[^mongo-testes][^res-mongo]

[^mongo-readme]: README do laboratório de MongoDB
[^mongo-testes]: MongoDB: testes
[^res-mongo]: Resultado dos testes do MongoDB
