---
titulo: Modelo de documentos
tipo: conceito
fontes: [mongo/01_colecoes.js, mongo/03_operacoes.js]
processo: llm-wiki
---

# Modelo de documentos no MongoDB (laboratório 2)

No relacional, as tabelas seguem as entidades. Em documentos, a modelagem
segue as consultas: o que é lido junto fica junto.[^colecoes]

| Coleção | Equivale a | Embutido | Referenciado |
|---|---|---|---|
| `clientes` | [Cliente](../tabelas/cliente.md) | | |
| `produtos` | [Produto](../tabelas/produto.md) | | |
| `servicos` | [CatalogoServico](../tabelas/catalogoservico.md) | | |
| `pedidos` | [PedidoVenda](../tabelas/pedidovenda.md) + [ItensPedido](../tabelas/itenspedido.md) | itens, com cópia do nome e do preço da compra | cliente (id + cópia do nome) |
| `ordens_servico` | [OrdemServico](../tabelas/ordemservico.md) | cópia do serviço contratado | cliente (id) |

## Decisões

- **Itens dentro do pedido**: sempre lidos com o pedido e não existem sem ele.[^colecoes]
- **Cópia do preço**: o pedido registra o momento da compra; mudar o preço depois não altera a venda.[^colecoes]
- **Dinheiro em Decimal128**: ponto flutuante binário não representa centavos exatamente.[^colecoes]
- **Estoque atômico**: o filtro `estoque >= quantidade` e o `$inc` negativo vão na mesma operação.[^operacoes]
- **Compensação**: se um item da venda falhar, as baixas já feitas são devolvidas. Ponto fraco: se a aplicação cair no meio, ninguém devolve.[^operacoes]
- **Sem RLS**: toda consulta de dados pessoais precisa do id do cliente; esquecer o filtro vaza dados.[^operacoes]

[^colecoes]: `mongo/01_colecoes.js`
[^operacoes]: `mongo/03_operacoes.js`
