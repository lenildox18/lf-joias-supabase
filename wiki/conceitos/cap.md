---
type: "Conceito"
title: "CAP"
description: "Num sistema distribuído com partição de rede, escolher entre consistência e disponibilidade."
tags: ["distribuido", "cache"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: az-caching
    resource: "https://learn.microsoft.com/azure/architecture/best-practices/caching"
    title: "Azure Architecture Center: Caching guidance"
  - id: api-config
    resource: "/raw/api/src/main/resources/application.properties"
    title: "Configuração da API"
  - id: api-vendas
    resource: "/raw/api/src/main/java/br/edu/ifpb/lfjoias/vendas/VendaController.java"
    title: "VendaController: compras e pedidos sem cache"
  - id: sql-transacoes
    resource: "/raw/sql/04_transacoes_e_versao.sql"
    title: "Script 04: venda transacional e versão"
---

O teorema CAP diz que um sistema distribuído oferece no máximo duas de três garantias: consistência, disponibilidade e tolerância a partição. Como partições de rede acontecem, a escolha real é entre consistência e disponibilidade.[^az-caching] A maioria dos caches distribuídos, incluindo o Redis, prioriza disponibilidade, então uma leitura pode trazer dado velho.[^az-caching]

# No LF Joias

- **Catálogo:** tolera uma cópia um pouco atrasada no [cache](cache-aside.md), com tempo de expiração.[^api-config]
- **Venda e estoque:** exigem o valor correto; por isso a venda nunca usa o cache e roda numa transação.[^api-vendas][^sql-transacoes]

O projeto usa uma única instância do PostgreSQL; o raciocínio vale para o conjunto API, Redis e banco.

[^az-caching]: Azure Architecture Center: Caching guidance
[^api-config]: Configuração da API
[^api-vendas]: VendaController: compras e pedidos sem cache
[^sql-transacoes]: Script 04: venda transacional e versão
