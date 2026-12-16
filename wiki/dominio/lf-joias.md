---
type: "Domínio"
title: "LF Joias"
description: "Joalheria com venda no varejo e serviços de banca, unificados num cadastro único de clientes."
tags: ["dominio"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: minimundo
    resource: "/raw/docs/MINIMUNDO.md"
    title: "Minimundo do LF Joias"
---

A LF Joias atua em duas frentes: venda de peças prontas no varejo e serviços de banca (conserto e fabricação sob encomenda). Antes do sistema, os dois fluxos eram controlados separados e à mão; o sistema unifica os clientes num cadastro único.[^minimundo]

# Atores

- **Cliente:** compra produtos e solicita serviços com o mesmo cadastro.[^minimundo]
- **Administrador:** dono ou funcionário; gerencia estoque, catálogo, vendas e ordens de serviço de todos.[^minimundo]

# Entidades

[Cliente](../tabelas/cliente.md), [Produto](../tabelas/produto.md), [CatalogoServico](../tabelas/catalogoservico.md), [PedidoVenda](../tabelas/pedidovenda.md), [ItensPedido](../tabelas/itenspedido.md), [OrdemServico](../tabelas/ordemservico.md) e [Administrador](../tabelas/administrador.md).[^minimundo] As regras estão em [regras de negócio](regras-de-negocio.md).

[^minimundo]: Minimundo do LF Joias
