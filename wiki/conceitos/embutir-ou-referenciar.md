---
type: "Conceito"
title: "Embutir ou referenciar"
description: "A decisão central da modelagem em documentos: guardar o dado relacionado dentro do documento ou ligar por id."
tags: ["mongodb", "modelagem"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: mongo-embutir
    resource: "https://www.mongodb.com/docs/current/data-modeling/concepts/embedding-vs-references/"
    title: "MongoDB: Embedded Data Versus References"
  - id: mongo-referencia
    resource: "https://www.mongodb.com/docs/manual/data-modeling/referencing/"
    title: "MongoDB: Reference Data in Your Schema"
  - id: mongo-limites
    resource: "https://www.mongodb.com/docs/manual/reference/limits/"
    title: "MongoDB: Limits and Thresholds"
  - id: mongo-colecoes
    resource: "/raw/mongo/01_colecoes.js"
    title: "MongoDB: coleções, validação e índices"
  - id: res-mongo
    resource: "/raw/resultados/testes_mongo.txt"
    title: "Resultado dos testes do MongoDB"
---

- **Embutir** guarda os dados relacionados no mesmo documento. A aplicação lê tudo de uma vez, com menos consultas.[^mongo-embutir]
- **Referenciar** guarda o id do outro documento. É preferível quando embutir duplicaria dados sem ganho de leitura que compense, por exemplo quando o dado embutido muda com frequência.[^mongo-referencia]
- Um documento BSON tem tamanho máximo de 16 MB, o que impede listas que crescem sem limite dentro de um documento.[^mongo-limites]

# No LF Joias

| Relação | Escolha | Motivo |
|---|---|---|
| Itens do pedido | embutidos em [pedidos](../colecoes/pedidos.md) | sempre lidos com o pedido, não existem sem ele |
| Preço e nome no item | copiados | o pedido registra o momento da compra |
| Cliente do pedido | referenciado (id e cópia do nome) | o cliente existe sozinho e tem muitos pedidos |
| Serviço da OS | copiado em [ordens_servico](../colecoes/ordens_servico.md) | o catálogo pode mudar depois |

As escolhas estão comentadas no script de coleções e fazem parte do [laboratório 2](../laboratorios/lab-2-mongodb.md).[^mongo-colecoes] O teste 8 confirma que mudar o preço do produto não altera o pedido antigo.[^res-mongo]

[^mongo-embutir]: MongoDB: Embedded Data Versus References
[^mongo-referencia]: MongoDB: Reference Data in Your Schema
[^mongo-limites]: MongoDB: Limits and Thresholds
[^mongo-colecoes]: MongoDB: coleções, validação e índices
[^res-mongo]: Resultado dos testes do MongoDB
