---
titulo: Regras de negócio
tipo: regra
fontes: [docs/MINIMUNDO.md, sql/01_schema_e_dados.sql, sql/03_rls_por_comando.sql, sql/04_transacoes_e_versao.sql]
processo: llm-wiki
---

# Regras de negócio e onde cada uma está

| Regra do minimundo[^minimundo] | Onde está no banco |
|---|---|
| 1. Cadastro único por CPF | `cpf UNIQUE` em [Cliente](tabelas/cliente.md)[^esquema] |
| 2. A venda reduz o estoque | função `registrar_venda` e `CHECK (estoque >= 0)` em [Produto](tabelas/produto.md)[^lab5] |
| 3. Pedido com total e status | [PedidoVenda](tabelas/pedidovenda.md); total calculado pela função de venda; status restrito a Pendente, Pago e Cancelado[^lab5] |
| 4. Catálogo de serviços com preço de referência | [CatalogoServico](tabelas/catalogoservico.md); o orçamento da OS pode ser diferente do preço base[^esquema] |
| 5. OS com natureza e etapas da banca | `CHECK` de `natureza` e `status` em [OrdemServico](tabelas/ordemservico.md)[^esquema] |
| 6. Cada cliente só vê o que é dele; admin vê tudo | políticas de [RLS](conceitos/row-level-security.md)[^rls] |
| 7. Catálogo para usuários autenticados; gestão só do admin | políticas de leitura `TO authenticated` e escrita do admin[^rls] |

[^minimundo]: `docs/MINIMUNDO.md`
[^esquema]: `sql/01_schema_e_dados.sql`
[^lab5]: `sql/04_transacoes_e_versao.sql`
[^rls]: `sql/03_rls_por_comando.sql`
