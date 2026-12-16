# Laboratório 2 — LF Joias em documentos (MongoDB)

O mesmo domínio do Supabase, modelado para o MongoDB pelas consultas, e não pelas
entidades. A explicação das decisões está em `../wiki/conceitos/modelo-de-documentos.md`.

| Arquivo | O que faz |
|---|---|
| `01_colecoes.js` | Recria o banco `lfjoias`: 5 coleções com validação (`$jsonSchema`) e índices |
| `02_dados.js` | Os mesmos clientes, produtos, serviços, pedido e OS do `sql/01_schema_e_dados.sql` |
| `03_operacoes.js` | Consultas por cliente, venda com baixa atômica de estoque e compensação, OS com bloqueio otimista, agregações |
| `04_testes.js` | Recria tudo e confere 13 regras (mostra OK/FALHOU e o total) |

## Como rodar

Precisa de um MongoDB (Community Server local, Docker ou um cluster gratuito do
MongoDB Atlas) e do `mongosh`. Na raiz do repositório:

```bash
# só os testes (já recriam o banco)
mongosh "mongodb://localhost:27017/lfjoias" mongo/04_testes.js

# ou passo a passo
mongosh "mongodb://localhost:27017/lfjoias" mongo/01_colecoes.js
mongosh "mongodb://localhost:27017/lfjoias" mongo/02_dados.js
mongosh "mongodb://localhost:27017/lfjoias" mongo/03_operacoes.js
```

Com Docker: `docker run -d -p 27017:27017 --name lfjoias-mongo mongo:7`.

## Diferenças importantes em relação ao Supabase

- **Sem RLS.** O isolamento entre clientes fica na aplicação: toda consulta de
  pedidos e OS exige o id do cliente (`pedidosDoCliente`, `ordensDoCliente`).
- **Sem transação na venda.** Cada baixa de estoque é atômica num documento, mas a
  venda de vários itens é uma sequência de operações com compensação. Se a
  aplicação cair no meio, o estoque baixado não é devolvido. Com um replica set
  (o Atlas já é um) daria para usar transação multidocumento; no PostgreSQL isso é
  a função `registrar_venda`.
