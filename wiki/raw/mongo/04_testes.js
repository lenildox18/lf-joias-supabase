// ============================================================
// LF JOIAS - LABORATÓRIO 2: TESTES DO MODELO EM DOCUMENTOS
// ============================================================
// Recria o banco lfjoias do zero e confere as regras.
// Uso (na raiz do repositório):
//   mongosh "mongodb://localhost:27017/lfjoias" mongo/04_testes.js
// ============================================================

const pasta = (typeof __dirname !== 'undefined') ? __dirname + '/' : 'mongo/';
var __lfjoiasSilencioso = true;
load(pasta + '01_colecoes.js');
load(pasta + '02_dados.js');
load(pasta + '03_operacoes.js');

const resultados = [];
function teste(nome, fn) {
  try {
    const detalhe = fn();
    resultados.push({ teste: nome, resultado: 'OK', detalhe: detalhe || '' });
  } catch (e) {
    resultados.push({ teste: nome, resultado: 'FALHOU', detalhe: e.message });
  }
}
function esperarErro(fn) {
  try { fn(); } catch (e) { return e; }
  throw new Error('era esperado um erro');
}
function igual(obtido, esperado, msg) {
  if (String(obtido) !== String(esperado)) throw new Error(msg + ': esperado ' + esperado + ', obtido ' + obtido);
  return msg + ' = ' + obtido;
}
const estoque = (id) => db.produtos.findOne({ _id: id }).estoque;

teste('CPF duplicado é recusado (índice único)', () => {
  const e = esperarErro(() => db.clientes.insertOne({ _id: 99, nome: 'Copia', cpf: '111.222.333-44', telefone: 'x' }));
  return 'erro ' + (e.code || e.message);
});

teste('Pedido traz os itens numa leitura só', () => {
  const p = pedidoCompleto(1);
  return igual(p.itens.length, 2, 'itens no pedido 1');
});

teste('Consulta por cliente não mistura clientes', () => {
  const ps = pedidosDoCliente(1);
  if (ps.some((p) => p.cliente.id !== 1)) throw new Error('veio pedido de outro cliente');
  return igual(ps.length, 1, 'pedidos do Hugo');
});

teste('Consulta sem cliente é recusada pela aplicação', () => {
  esperarErro(() => pedidosDoCliente(undefined));
  return 'clienteId obrigatório';
});

let pedidoNovo;
teste('Venda baixa o estoque e calcula o total', () => {
  pedidoNovo = registrarVenda(2, [{ produtoId: 1, quantidade: 2 }, { produtoId: 4, quantidade: 1 }]);
  const p = pedidoCompleto(pedidoNovo);
  igual(estoque(1), 13, 'estoque corrente');
  igual(estoque(4), 4, 'estoque brinco');
  return igual(p.valorTotal.toString(), '920.00', 'total');
});

teste('Venda sem estoque é recusada e compensada', () => {
  const antes = estoque(1);
  const e = esperarErro(() => registrarVenda(3, [{ produtoId: 1, quantidade: 1 }, { produtoId: 2, quantidade: 50 }]));
  igual(estoque(1), antes, 'estoque do 1º item devolvido');
  return e.message;
});

teste('Venda recusada não cria pedido', () => {
  return igual(db.pedidos.countDocuments({ 'cliente.id': 3 }), 0, 'pedidos da Anne');
});

teste('Mudar o preço não altera vendas passadas (cópia no pedido)', () => {
  db.produtos.updateOne({ _id: 1 }, { $set: { precoVenda: NumberDecimal('999.00') }, $inc: { versao: 1 } });
  const item = pedidoCompleto(1).itens.find((i) => i.produtoId === 1);
  return igual(item.precoUnitario.toString(), '120.00', 'preço no pedido 1');
});

teste('Atualizar OS com a versão certa', () => {
  const os = db.ordens_servico.findOne({ _id: 1 });
  return igual(atualizarOS(1, os.versao, { status: 'Acabamento' }), os.versao + 1, 'nova versão');
});

teste('Versão antiga gera conflito', () => {
  const e = esperarErro(() => atualizarOS(1, 1, { status: 'Pronto' }));
  igual(db.ordens_servico.findOne({ _id: 1 }).status, 'Acabamento', 'status preservado');
  return e.message;
});

teste('Validação recusa natureza inválida', () => {
  const e = esperarErro(() => db.ordens_servico.insertOne({ _id: 99, clienteId: 1, servico: { id: 1, nome: 'x' },
    natureza: 'Conserto', descricaoPeca: 'x', dataEntrada: new Date(), status: 'Na Banca', versao: 1 }));
  return 'erro ' + (e.code || e.message);
});

teste('Validação recusa estoque negativo', () => {
  const e = esperarErro(() => db.produtos.insertOne({ _id: 99, nome: 'x', precoVenda: NumberDecimal('1'), estoque: -1, versao: 1 }));
  return 'erro ' + (e.code || e.message);
});

teste('Agregação: vendido por metal', () => {
  const r = vendidoPorMetal();
  return r.map((x) => x._id + ': ' + x.pecas + ' peça(s)').join('; ');
});

const ok = resultados.filter((r) => r.resultado === 'OK').length;
resultados.forEach((r, i) => print(String(i + 1).padStart(2) + '. [' + r.resultado + '] ' + r.teste + (r.detalhe ? ' — ' + r.detalhe : '')));
print('TOTAL: ' + ok + ' de ' + resultados.length + ' OK');
