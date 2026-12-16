// ============================================================
// LF JOIAS - LABORATÓRIO 2: MODELO DE DOCUMENTOS (MongoDB)
// 03 - Operações: consultas, venda atômica e bloqueio otimista
// ============================================================
// Uso: mongosh "mongodb://localhost:27017/lfjoias" mongo/03_operacoes.js
//      (define as funções e mostra exemplos de consulta)
// ============================================================

db = db.getSiblingDB('lfjoias');

// ------------------------------------------------------------
// 1. ISOLAMENTO ENTRE CLIENTES
//    O MongoDB não tem RLS. No Supabase, um SELECT sem filtro devolve
//    só as linhas do usuário; aqui devolveria os pedidos de todos.
//    Por isso TODA consulta de dados pessoais passa por funções que
//    exigem o id do cliente logado. Esquecer esse filtro vaza dados.
// ------------------------------------------------------------
function pedidosDoCliente(clienteId) {
  if (!Number.isInteger(clienteId)) throw new Error('clienteId obrigatório');
  return db.pedidos.find({ 'cliente.id': clienteId }).sort({ data: -1 }).toArray();
}

function ordensDoCliente(clienteId) {
  if (!Number.isInteger(clienteId)) throw new Error('clienteId obrigatório');
  return db.ordens_servico.find({ clienteId: clienteId }).sort({ dataEntrada: -1 }).toArray();
}

// ------------------------------------------------------------
// 2. VENDA COM BAIXA DE ESTOQUE ATÔMICA + COMPENSAÇÃO
//    - O filtro "estoque >= quantidade" e o $inc negativo vão na MESMA
//      operação (findOneAndUpdate). Cada documento é atualizado de forma
//      atômica, então duas compras do último item não passam as duas.
//    - Sem transação, a venda de vários itens é uma sequência de
//      operações. Se um item falhar, as baixas já feitas são DEVOLVIDAS
//      (compensação). Ponto fraco: se a aplicação cair no meio, ninguém
//      devolve. Com MongoDB em replica set (ex.: Atlas) daria para usar
//      uma transação multidocumento; no PostgreSQL isso é a função
//      registrar_venda, que é uma transação só.
// ------------------------------------------------------------
function proximoId(colecao) {
  const ultimo = db.getCollection(colecao).find({}, { _id: 1 }).sort({ _id: -1 }).limit(1).toArray();
  return ultimo.length ? ultimo[0]._id + 1 : 1;
}

function registrarVenda(clienteId, itens) {
  const cliente = db.clientes.findOne({ _id: clienteId });
  if (!cliente) throw new Error('Cliente ' + clienteId + ' não encontrado');
  if (!Array.isArray(itens) || itens.length === 0) throw new Error('Informe ao menos um item');

  // Soma itens repetidos e ordena por produto
  const porProduto = {};
  for (const i of itens) {
    if (!Number.isInteger(i.produtoId) || !Number.isInteger(i.quantidade) || i.quantidade <= 0) {
      throw new Error('Item inválido: ' + JSON.stringify(i));
    }
    porProduto[i.produtoId] = (porProduto[i.produtoId] || 0) + i.quantidade;
  }
  const ids = Object.keys(porProduto).map(Number).sort((a, b) => a - b);

  const baixados = [];   // para compensar se algo falhar
  const linhas = [];
  try {
    for (const id of ids) {
      const qtd = porProduto[id];
      const produto = db.produtos.findOneAndUpdate(
        { _id: id, estoque: { $gte: qtd } },
        { $inc: { estoque: -qtd, versao: 1 } },
        { returnDocument: 'after' }
      );
      if (!produto) throw new Error('Produto ' + id + ' inexistente ou sem estoque suficiente');
      baixados.push({ id: id, qtd: qtd });
      linhas.push({ produtoId: id, nome: produto.nome, metal: produto.metal, quantidade: NumberInt(qtd), precoUnitario: produto.precoVenda });
    }

    // Total calculado em centavos inteiros para não acumular erro
    const centavos = linhas.reduce((s, l) =>
      s + Math.round(parseFloat(l.precoUnitario.toString()) * 100) * l.quantidade, 0);
    const pedido = {
      _id: proximoId('pedidos'),
      cliente: { id: cliente._id, nome: cliente.nome },   // cópia do nome para listagens
      data: new Date(),
      status: 'Pendente',
      valorTotal: NumberDecimal((centavos / 100).toFixed(2)),
      itens: linhas
    };
    db.pedidos.insertOne(pedido);
    return pedido._id;
  } catch (erro) {
    // COMPENSAÇÃO: devolve o que já tinha sido baixado
    for (const b of baixados) {
      db.produtos.updateOne({ _id: b.id }, { $inc: { estoque: b.qtd, versao: 1 } });
    }
    throw erro;
  }
}

// ------------------------------------------------------------
// 3. BLOQUEIO OTIMISTA NA OS (mesma ideia da coluna versao no SQL)
//    Só atualiza se a versão ainda for a que o funcionário leu.
// ------------------------------------------------------------
function atualizarOS(osId, versaoLida, campos) {
  const r = db.ordens_servico.updateOne(
    { _id: osId, versao: versaoLida },
    { $set: campos, $inc: { versao: 1 } }
  );
  if (r.matchedCount === 1) return versaoLida + 1;
  if (db.ordens_servico.countDocuments({ _id: osId }) === 0) throw new Error('OS ' + osId + ' não encontrada');
  throw new Error('Conflito: a OS ' + osId + ' foi alterada por outra pessoa');
}

// ------------------------------------------------------------
// 4. CONSULTAS QUE O MODELO FAVORECE
// ------------------------------------------------------------
// Um pedido completo numa leitura só (no SQL: PedidoVenda + ItensPedido + Produto)
function pedidoCompleto(pedidoId) {
  return db.pedidos.findOne({ _id: pedidoId });
}

// Quanto foi vendido por metal (agregação sobre os itens embutidos)
function vendidoPorMetal() {
  return db.pedidos.aggregate([
    { $match: { status: { $ne: 'Cancelado' } } },
    { $unwind: '$itens' },
    { $group: { _id: '$itens.metal',
                pecas: { $sum: '$itens.quantidade' },
                total: { $sum: { $multiply: ['$itens.precoUnitario', '$itens.quantidade'] } } } },
    { $sort: { _id: 1 } }
  ]).toArray();
}

// Fila da banca: OS abertas por etapa
function filaDaBanca() {
  return db.ordens_servico.aggregate([
    { $match: { status: { $nin: ['Entregue'] } } },
    { $group: { _id: '$status', quantidade: { $sum: 1 } } },
    { $sort: { _id: 1 } }
  ]).toArray();
}

if (typeof __lfjoiasSilencioso === 'undefined') {
  print('--- Pedidos do cliente 1 (Hugo) ---');
  printjson(pedidosDoCliente(1));
  print('--- OS do cliente 3 (Anne) ---');
  printjson(ordensDoCliente(3));
  print('--- Vendido por metal ---');
  printjson(vendidoPorMetal());
  print('--- Fila da banca ---');
  printjson(filaDaBanca());
}
