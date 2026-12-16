---
type: "Coleção MongoDB"
title: "pedidos"
description: "Pedidos de venda com os itens embutidos e cópia do preço da compra."
tags: ["mongodb"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: mongo-colecoes
    resource: "/raw/mongo/01_colecoes.js"
    title: "MongoDB: coleções, validação e índices"
  - id: mongo-operacoes
    resource: "/raw/mongo/03_operacoes.js"
    title: "MongoDB: consultas, venda e bloqueio otimista"
---

Equivale a [PedidoVenda](../tabelas/pedidovenda.md) com [ItensPedido](../tabelas/itenspedido.md) no modelo relacional.[^mongo-colecoes]


# Estrutura

- `cliente`: id do cliente e cópia do nome, para listar sem junção.[^mongo-colecoes]
- `itens`: lista com pelo menos um item; cada item guarda `produtoId`, nome, metal, quantidade e `precoUnitario`.[^mongo-colecoes]
- `status`: Pendente, Pago ou Cancelado.[^mongo-colecoes]
- Índice `pedidos_do_cliente` por cliente e data, para "meus pedidos".[^mongo-colecoes]

Por que embutir: [embutir ou referenciar](../conceitos/embutir-ou-referenciar.md). Sem RLS, a consulta exige o id do cliente (`pedidosDoCliente`).[^mongo-operacoes]

[^mongo-colecoes]: MongoDB: coleções, validação e índices
[^mongo-operacoes]: MongoDB: consultas, venda e bloqueio otimista
