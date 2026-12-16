---
type: "Laboratório"
title: "Laboratório 2: modelo de documentos no MongoDB"
description: "O mesmo domínio da joalheria modelado para MongoDB pelas consultas, com validação e venda atômica."
tags: ["mongodb", "modelagem"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: mongo-colecoes
    resource: "/raw/mongo/01_colecoes.js"
    title: "MongoDB: coleções, validação e índices"
  - id: mongo-dados
    resource: "/raw/mongo/02_dados.js"
    title: "MongoDB: dados de exemplo"
  - id: mongo-operacoes
    resource: "/raw/mongo/03_operacoes.js"
    title: "MongoDB: consultas, venda e bloqueio otimista"
  - id: res-mongo
    resource: "/raw/resultados/testes_mongo.txt"
    title: "Resultado dos testes do MongoDB"
---

O laboratório remodela o LF Joias para documentos: em vez de seguir as entidades, a modelagem segue o que é lido junto.[^mongo-colecoes]

# Conceitos

- [Embutir ou referenciar](../conceitos/embutir-ou-referenciar.md)
- [Compensação](../conceitos/compensacao.md): a venda de vários itens sem transação.
- [Bloqueio otimista](../conceitos/bloqueio-otimista.md), na versão para documentos.

# O que foi feito no LF Joias

- Cinco coleções no lugar de seis tabelas: [clientes](../colecoes/clientes.md), [produtos](../colecoes/produtos.md), [servicos](../colecoes/servicos.md), [pedidos](../colecoes/pedidos.md) e [ordens_servico](../colecoes/ordens_servico.md).[^mongo-colecoes]
- Validação com `$jsonSchema` e índice único de CPF.[^mongo-colecoes]
- Os mesmos cenários de dados do script SQL.[^mongo-dados]
- Venda com baixa atômica por documento e compensação; OS com versão.[^mongo-operacoes]

# Resultado

Num MongoDB 7: 13 de 13 testes OK.[^res-mongo] Comparação com o relacional em [relacional ou documentos](../consultas/relacional-ou-documentos.md).

Como repetir: [rodar os testes do MongoDB](../playbooks/rodar-testes-mongo.md).

[^mongo-colecoes]: MongoDB: coleções, validação e índices
[^mongo-dados]: MongoDB: dados de exemplo
[^mongo-operacoes]: MongoDB: consultas, venda e bloqueio otimista
[^res-mongo]: Resultado dos testes do MongoDB
