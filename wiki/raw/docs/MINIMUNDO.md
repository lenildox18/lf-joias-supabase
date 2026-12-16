# Minimundo — Sistema de Gestão Integrada LF Joias

## Contexto

A LF Joias é uma joalheria que atua em duas frentes ao mesmo tempo: a **venda no varejo**
de peças prontas (anéis, correntes, pulseiras, brincos) e a **prestação de serviços de
banca/oficina** — conserto de peças danificadas e fabricação de peças sob encomenda
(como alianças personalizadas).

Antes do sistema, esses dois fluxos eram controlados de forma separada e manual, o que
dificultava saber, por exemplo, se um cliente que trouxe uma peça pra soldar também é o
mesmo cliente que comprou um produto na loja — ou acompanhar em que etapa está uma
encomenda. O sistema unifica os dois fluxos em um cadastro único de clientes.

## Atores

- **Cliente**: pessoa que compra produtos prontos e/ou solicita serviços na banca. Pode
  interagir com os dois fluxos usando o mesmo cadastro.
- **Administrador**: dono ou funcionário da loja. Responsável por gerenciar o estoque,
  o catálogo de serviços, e acompanhar/atualizar o andamento de vendas e ordens de
  serviço de todos os clientes.

## Regras de negócio

1. **Cadastro único de clientes.** Um cliente é identificado por CPF (único). O mesmo
   cadastro é usado tanto para compras no varejo quanto para solicitações de serviço —
   não existem cadastros separados para "comprador" e "cliente da banca".

2. **Catálogo de produtos.** A loja mantém um catálogo de peças prontas, cada uma com
   metal (ouro 18k, prata 925 etc.), tipo (anel, colar, pulseira, brinco), preço de
   venda e quantidade em estoque. A venda de um produto reduz o estoque disponível.

3. **Pedidos de venda.** Um pedido de venda agrupa um ou mais produtos comprados por um
   cliente em um mesmo momento, com um valor total e um status (ex.: Pendente, Pago).

4. **Catálogo de serviços.** A banca oferece um conjunto padronizado de serviços (solda
   em prata, solda em ouro, polimento, fabricação de aliança, cravação de pedra), cada
   um com um preço de referência e um prazo médio de entrega. Esse catálogo serve de
   base para os orçamentos, mas o valor final de uma ordem de serviço pode divergir do
   preço de referência (por exemplo, o preço de uma fabricação de aliança depende do
   peso do ouro usado, que varia por encomenda).

5. **Ordens de Serviço (OS).** Toda peça trazida por um cliente para reparo ou
   fabricação gera uma OS, que registra: a descrição da peça, observações técnicas
   (medidas, gravações), o serviço vinculado ao catálogo, a data de entrada, a previsão
   de entrega, o valor orçado e o status atual do fluxo de produção (Aguardando
   Aprovação → Na Banca → Fundição → Acabamento → Pronto → Entregue). Uma OS é
   classificada por natureza: **Reparo** (conserto de peça já existente) ou
   **Encomenda** (fabricação de peça nova).

6. **Isolamento de dados entre clientes.** Cada cliente só pode visualizar e
   interagir com os próprios pedidos de venda e as próprias ordens de serviço —
   nunca com os de outro cliente. O administrador da loja, por sua vez, tem acesso
   irrestrito a todos os pedidos e ordens de serviço de todos os clientes, para poder
   gerenciar o negócio como um todo. Essa regra é a motivação central da modelagem de
   segurança feita na etapa de Banco de Dados 2 (Row Level Security no Supabase).

7. **Catálogo é público, gestão é restrita.** Qualquer usuário autenticado pode
   consultar o catálogo de produtos e de serviços (para simular a experiência de um
   cliente navegando na loja antes de comprar), mas apenas o administrador pode
   cadastrar, editar ou remover itens desse catálogo.

## Entidades identificadas

| Entidade | O que representa |
|---|---|
| Cliente | Pessoa cadastrada que compra produtos e/ou solicita serviços |
| Produto | Peça pronta disponível para venda no varejo |
| CatalogoServico | Tipo de serviço padronizado oferecido pela banca |
| PedidoVenda | Cabeçalho de uma compra de produtos por um cliente |
| ItensPedido | Cada produto (e quantidade) dentro de um pedido de venda |
| OrdemServico | Registro de um conserto ou encomenda feito por um cliente |
| Administrador | Usuário com acesso irrestrito ao sistema (dono/funcionário) |

## Escopo de segurança (Banco de Dados 2)

A partir do minimundo acima, a regra de negócio nº 6 e nº 7 foram traduzidas em Row
Level Security no Supabase: cada tabela sensível (Cliente, PedidoVenda, ItensPedido,
OrdemServico) tem uma política que só libera uma linha para quem é o dono dela ou para
o administrador; as tabelas de catálogo (Produto, CatalogoServico) têm leitura liberada
para qualquer usuário autenticado, mas escrita restrita ao administrador. Os detalhes
técnicos dessa implementação estão em `docs/EXPLICACAO-POLITICAS.md`.
