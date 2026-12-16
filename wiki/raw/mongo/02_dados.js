// ============================================================
// LF JOIAS - LABORATÓRIO 2: MODELO DE DOCUMENTOS (MongoDB)
// 02 - Dados de exemplo (os mesmos cenários do script SQL 01)
// ============================================================
// Uso: mongosh "mongodb://localhost:27017/lfjoias" mongo/02_dados.js
// ============================================================

db = db.getSiblingDB('lfjoias');
const D = (v) => NumberDecimal(v);

db.clientes.insertMany([
  { _id: 1, nome: 'Hugo Feitosa',  cpf: '111.222.333-44', email: 'hugo.feitosa@email.com',  telefone: '(83) 99911-1111', endereco: 'Rua das Pedras, 100, Centro, Esperança-PB' },
  { _id: 2, nome: 'Alvaro Magnum', cpf: '222.333.444-55', email: 'alvaro.magnum@email.com', telefone: '(83) 98822-2222', endereco: 'Av. Campina Grande, 500, Esperança-PB' },
  { _id: 3, nome: 'Anne Silva',    cpf: '333.444.555-66', email: 'anne.silva@email.com',    telefone: '(83) 97733-3333', endereco: 'Rua do Sol, 45, Esperança-PB' }
]);

db.produtos.insertMany([
  { _id: 1, nome: 'Corrente Veneziana 60cm', metal: 'Prata 925', tipo: 'Colar',    precoVenda: D('120.00'),  estoque: 15, versao: 1 },
  { _id: 2, nome: 'Anel Solitário Zircônia', metal: 'Ouro 18k',  tipo: 'Anel',     precoVenda: D('1850.00'), estoque: 3,  versao: 1 },
  { _id: 3, nome: 'Pulseira Grumet 5mm',     metal: 'Prata 925', tipo: 'Pulseira', precoVenda: D('250.00'),  estoque: 8,  versao: 1 },
  { _id: 4, nome: 'Brinco Argola Pequena',   metal: 'Ouro 18k',  tipo: 'Brinco',   precoVenda: D('680.00'),  estoque: 5,  versao: 1 }
]);

db.servicos.insertMany([
  { _id: 1, nomeServico: 'Solda em Prata',        precoBase: D('30.00'),   prazoMedioDias: 2 },
  { _id: 2, nomeServico: 'Solda em Ouro',         precoBase: D('60.00'),   prazoMedioDias: 2 },
  { _id: 3, nomeServico: 'Polimento e Limpeza',   precoBase: D('40.00'),   prazoMedioDias: 1 },
  { _id: 4, nomeServico: 'Fabricação de Aliança', precoBase: D('1500.00'), prazoMedioDias: 10 },
  { _id: 5, nomeServico: 'Cravação de Pedra',     precoBase: D('80.00'),   prazoMedioDias: 3 }
]);

// CENÁRIO A: Hugo compra uma corrente e uma pulseira.
// Os itens ficam DENTRO do pedido, com o nome e o preço do momento da compra.
db.pedidos.insertOne({
  _id: 1,
  cliente: { id: 1, nome: 'Hugo Feitosa' },
  data: new Date('2026-01-20T10:00:00Z'),
  status: 'Pago',
  valorTotal: D('370.00'),
  itens: [
    { produtoId: 1, nome: 'Corrente Veneziana 60cm', metal: 'Prata 925', quantidade: 1, precoUnitario: D('120.00') },
    { produtoId: 3, nome: 'Pulseira Grumet 5mm',     metal: 'Prata 925', quantidade: 1, precoUnitario: D('250.00') }
  ]
});

// CENÁRIOS B, C e D: ordens de serviço. O serviço contratado é copiado
// (nome e preço base), porque o catálogo pode mudar depois.
db.ordens_servico.insertMany([
  { _id: 1, clienteId: 2, servico: { id: 2, nome: 'Solda em Ouro', precoBase: D('60.00') },
    natureza: 'Reparo', descricaoPeca: 'Corrente Cartier Ouro', observacoes: 'Solda em dois pontos perto do fecho',
    dataEntrada: new Date('2026-02-01T09:00:00Z'), previsaoEntrega: new Date('2026-02-05'), dataConclusao: null,
    valorOrcamento: D('60.00'), status: 'Na Banca', versao: 1 },
  { _id: 2, clienteId: 3, servico: { id: 4, nome: 'Fabricação de Aliança', precoBase: D('1500.00') },
    natureza: 'Encomenda', descricaoPeca: 'Par de Alianças 8mm Abaulada', observacoes: 'Gravação: Anne & Marcos 12/12/26. Ouro fosco.',
    dataEntrada: new Date('2026-02-02T09:00:00Z'), previsaoEntrega: new Date('2026-02-15'), dataConclusao: null,
    valorOrcamento: D('3200.00'), status: 'Fundição', versao: 1 },
  { _id: 3, clienteId: 1, servico: { id: 3, nome: 'Polimento e Limpeza', precoBase: D('40.00') },
    natureza: 'Reparo', descricaoPeca: 'Aliança antiga de moeda', observacoes: 'Cliente aguardou na loja',
    dataEntrada: new Date('2026-02-03T14:00:00Z'), previsaoEntrega: null, dataConclusao: new Date('2026-02-03T15:00:00Z'),
    valorOrcamento: D('40.00'), status: 'Entregue', versao: 1 }
]);

print('Dados inseridos: ' + ['clientes', 'produtos', 'servicos', 'pedidos', 'ordens_servico']
  .map((c) => c + '=' + db.getCollection(c).countDocuments()).join(', '));
