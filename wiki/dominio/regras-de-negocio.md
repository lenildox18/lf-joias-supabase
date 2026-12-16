---
type: "Regra de Negócio"
title: "Regras de negócio do LF Joias"
description: "As sete regras do minimundo e onde cada uma está implementada."
tags: ["dominio", "regras"]
generated: { by: "claude/claude-opus-5-5", at: "2026-12-16T14:30:00Z" }
sources:
  - id: minimundo
    resource: "/raw/docs/MINIMUNDO.md"
    title: "Minimundo do LF Joias"
  - id: sql-esquema
    resource: "/raw/sql/01_schema_e_dados.sql"
    title: "Script 01: esquema e dados de exemplo"
  - id: sql-transacoes
    resource: "/raw/sql/04_transacoes_e_versao.sql"
    title: "Script 04: venda transacional e versão"
  - id: sql-rls-v2
    resource: "/raw/sql/03_rls_por_comando.sql"
    title: "Script 03: políticas por comando"
---

| Regra do minimundo[^minimundo] | Onde está |
|---|---|
| 1. Cadastro único por CPF | `cpf UNIQUE` em [Cliente](../tabelas/cliente.md)[^sql-esquema] |
| 2. A venda reduz o estoque | [registrar_venda](../funcoes/registrar_venda.md) e `CHECK (estoque >= 0)`[^sql-transacoes] |
| 3. Pedido com total e status | total calculado pela função de venda; status Pendente, Pago ou Cancelado[^sql-transacoes] |
| 4. Catálogo de serviços com preço de referência | [CatalogoServico](../tabelas/catalogoservico.md); o orçamento da OS pode ser diferente[^sql-esquema] |
| 5. OS com natureza e etapas da banca | `CHECK` de `natureza` e `status` em [OrdemServico](../tabelas/ordemservico.md)[^sql-esquema] |
| 6. Cada cliente só vê o que é dele; admin vê tudo | políticas de [RLS](../conceitos/row-level-security.md)[^sql-rls-v2] |
| 7. Catálogo para autenticados; gestão só do admin | leitura `TO authenticated`, escrita do admin[^sql-rls-v2] |

O contexto do negócio está em [LF Joias](lf-joias.md).

[^minimundo]: Minimundo do LF Joias
[^sql-esquema]: Script 01: esquema e dados de exemplo
[^sql-transacoes]: Script 04: venda transacional e versão
[^sql-rls-v2]: Script 03: políticas por comando
