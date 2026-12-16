// ============================================================
// LF JOIAS - LABORATÓRIO 2: MODELO DE DOCUMENTOS (MongoDB)
// 01 - Coleções, validação e índices
// ============================================================
// No relacional, as tabelas seguem as entidades (normalização).
// Aqui, os documentos seguem as CONSULTAS: o que é lido junto fica
// junto. Regras usadas para decidir embutir x referenciar:
//
//   Embutir quando o dado...       Referenciar quando o dado...
//   - é sempre lido com o pai      - existe sozinho
//   - não existe sem o pai         - cresce sem limite
//   - não cresce sem limite        - é compartilhado por muitos
//
// Resultado (5 coleções no lugar de 6 tabelas):
//   clientes        documento próprio (CPF com índice único)
//   produtos        documento próprio
//   servicos        documento próprio (catálogo da banca)
//   pedidos         itens EMBUTIDOS, com cópia de nome e preço da compra;
//                   cliente REFERENCIADO (id) + cópia do nome para listagem
//   ordens_servico  cópia do serviço contratado; cliente REFERENCIADO
//
// Não existe tabela "ItensPedido": os itens vivem dentro do pedido.
// Não existe RLS: o isolamento entre clientes fica com a aplicação
// (veja 03_consultas.js).
//
// Uso (na raiz do repositório):
//   mongosh "mongodb://localhost:27017/lfjoias" mongo/01_colecoes.js
// ============================================================

db = db.getSiblingDB('lfjoias');
db.dropDatabase();

// Dinheiro em Decimal128: ponto flutuante binário não representa 0,10 exatamente
const dinheiro = { bsonType: 'decimal' };

db.createCollection('clientes', {
  validator: { $jsonSchema: {
    bsonType: 'object',
    required: ['_id', 'nome', 'cpf', 'telefone'],
    properties: {
      _id:      { bsonType: 'int' },
      nome:     { bsonType: 'string', maxLength: 100 },
      cpf:      { bsonType: 'string', pattern: '^[0-9]{3}\\.[0-9]{3}\\.[0-9]{3}-[0-9]{2}$' },
      email:    { bsonType: ['string', 'null'] },
      telefone: { bsonType: 'string' },
      endereco: { bsonType: ['string', 'null'] }
    }
  } }
});
db.clientes.createIndex({ cpf: 1 }, { unique: true, name: 'cpf_unico' });

db.createCollection('produtos', {
  validator: { $jsonSchema: {
    bsonType: 'object',
    required: ['_id', 'nome', 'precoVenda', 'estoque', 'versao'],
    properties: {
      _id:        { bsonType: 'int' },
      nome:       { bsonType: 'string' },
      metal:      { bsonType: 'string' },
      tipo:       { bsonType: 'string' },
      precoVenda: dinheiro,
      estoque:    { bsonType: 'int', minimum: 0 },
      versao:     { bsonType: 'int', minimum: 1 }
    }
  } }
});
db.produtos.createIndex({ tipo: 1, metal: 1 }, { name: 'vitrine_tipo_metal' });

db.createCollection('servicos', {
  validator: { $jsonSchema: {
    bsonType: 'object',
    required: ['_id', 'nomeServico'],
    properties: {
      _id:            { bsonType: 'int' },
      nomeServico:    { bsonType: 'string' },
      precoBase:      dinheiro,
      prazoMedioDias: { bsonType: 'int', minimum: 0 }
    }
  } }
});

db.createCollection('pedidos', {
  validator: { $jsonSchema: {
    bsonType: 'object',
    required: ['_id', 'cliente', 'data', 'status', 'valorTotal', 'itens'],
    properties: {
      _id:        { bsonType: 'int' },
      cliente:    { bsonType: 'object', required: ['id', 'nome'],
                    properties: { id: { bsonType: 'int' }, nome: { bsonType: 'string' } } },
      data:       { bsonType: 'date' },
      status:     { enum: ['Pendente', 'Pago', 'Cancelado'] },
      valorTotal: dinheiro,
      itens: {
        bsonType: 'array', minItems: 1,
        items: { bsonType: 'object',
                 required: ['produtoId', 'nome', 'quantidade', 'precoUnitario'],
                 properties: {
                   produtoId:     { bsonType: 'int' },
                   nome:          { bsonType: 'string' },
                   metal:         { bsonType: 'string' },
                   quantidade:    { bsonType: 'int', minimum: 1 },
                   precoUnitario: dinheiro
                 } }
      }
    }
  } }
});
// "Meus pedidos, do mais recente para o mais antigo"
db.pedidos.createIndex({ 'cliente.id': 1, data: -1 }, { name: 'pedidos_do_cliente' });

db.createCollection('ordens_servico', {
  validator: { $jsonSchema: {
    bsonType: 'object',
    required: ['_id', 'clienteId', 'servico', 'natureza', 'descricaoPeca', 'dataEntrada', 'status', 'versao'],
    properties: {
      _id:           { bsonType: 'int' },
      clienteId:     { bsonType: 'int' },
      servico:       { bsonType: 'object', required: ['id', 'nome'],
                       properties: { id: { bsonType: 'int' }, nome: { bsonType: 'string' }, precoBase: dinheiro } },
      natureza:      { enum: ['Reparo', 'Encomenda'] },
      descricaoPeca: { bsonType: 'string' },
      observacoes:   { bsonType: ['string', 'null'] },
      dataEntrada:   { bsonType: 'date' },
      previsaoEntrega: { bsonType: ['date', 'null'] },
      dataConclusao: { bsonType: ['date', 'null'] },
      valorOrcamento: { bsonType: ['decimal', 'null'] },
      status:        { enum: ['Aguardando Aprovacao', 'Na Banca', 'Fundição', 'Acabamento', 'Pronto', 'Entregue'] },
      versao:        { bsonType: 'int', minimum: 1 }
    }
  } }
});
db.ordens_servico.createIndex({ clienteId: 1, status: 1 }, { name: 'os_do_cliente' });

print('Coleções criadas: ' + db.getCollectionNames().sort().join(', '));
