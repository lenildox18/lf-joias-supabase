-- SGBD: PostgreSQL (Supabase)
-- BANCO DE DADOS: LF JOIAS
-- Script adaptado a partir da versão MySQL/MariaDB

-- ============================================================
-- 0. LIMPEZA (opcional, útil se for rodar o script várias vezes)
-- ============================================================
DROP TABLE IF EXISTS ItensPedido CASCADE;
DROP TABLE IF EXISTS PedidoVenda CASCADE;
DROP TABLE IF EXISTS OrdemServico CASCADE;
DROP TABLE IF EXISTS CatalogoServico CASCADE;
DROP TABLE IF EXISTS Produto CASCADE;
DROP TABLE IF EXISTS Cliente CASCADE;

-- ============================================================
-- 1. Tabela de Clientes
-- ============================================================
CREATE TABLE Cliente (
    idCliente INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cpf VARCHAR(14) NOT NULL UNIQUE,
    email VARCHAR(100),
    telefone VARCHAR(20) NOT NULL,
    endereco VARCHAR(255)
);

-- ============================================================
-- 2. Tabela de Produtos (Peças prontas para venda varejo)
-- ============================================================
CREATE TABLE Produto (
    idProduto INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    metal VARCHAR(50),               -- Ex: Ouro 18k, Prata 925
    tipo VARCHAR(50),                -- Ex: Anel, Colar, Pulseira
    precoVenda DECIMAL(10, 2) NOT NULL,
    estoque INT NOT NULL DEFAULT 0
);

-- ============================================================
-- 3. Tabela de Catálogo de Serviços (Padronização dos serviços oferecidos)
-- ============================================================
CREATE TABLE CatalogoServico (
    idTipoServico INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nomeServico VARCHAR(50) NOT NULL,  -- Ex: "Solda em Ouro", "Fabricação Aliança"
    precoBase DECIMAL(10, 2),          -- Preço de referência
    prazoMedioDias INT                 -- Estimativa de dias para entregar
);

-- ============================================================
-- 4. Tabela de Pedidos de Venda (Cabeçalho da venda)
-- ============================================================
CREATE TABLE PedidoVenda (
    idPedido INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    dataPedido TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    valorTotal DECIMAL(10, 2),
    status VARCHAR(20) DEFAULT 'Pendente',
    idCliente INT NOT NULL,
    CONSTRAINT fk_pedido_cliente FOREIGN KEY (idCliente) REFERENCES Cliente (idCliente)
);

-- ============================================================
-- 5. Tabela de Itens do Pedido (Relaciona Venda com Produtos)
-- ============================================================
CREATE TABLE ItensPedido (
    idItem INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    quantidade INT NOT NULL,
    precoUnitario DECIMAL(10, 2) NOT NULL,
    idPedido INT NOT NULL,
    idProduto INT NOT NULL,
    CONSTRAINT fk_itens_pedido FOREIGN KEY (idPedido) REFERENCES PedidoVenda (idPedido),
    CONSTRAINT fk_itens_produto FOREIGN KEY (idProduto) REFERENCES Produto (idProduto)
);

-- ============================================================
-- 6. Tabela de Ordens de Serviço (Controle de Banca)
-- ============================================================
-- Observação: PostgreSQL não suporta ENUM(...) inline como o MySQL.
-- A opção mais simples de manter/alterar é VARCHAR + CHECK constraint.
CREATE TABLE OrdemServico (
    idOS INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    idCliente INT NOT NULL,
    idTipoServico INT NOT NULL,

    -- Diferencia conserto rápido de fabricação demorada
    natureza VARCHAR(20) NOT NULL CHECK (natureza IN ('Reparo', 'Encomenda')),

    descricaoPeca VARCHAR(255) NOT NULL, -- Ex: "Corrente partida" ou "Aliança modelo X"
    observacoes TEXT,                    -- Detalhes técnicos (medida, gravação)

    dataEntrada TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    previsaoEntrega DATE,
    dataConclusao TIMESTAMP,

    valorOrcamento DECIMAL(10, 2),

    -- Controle de fluxo na banca
    status VARCHAR(30) DEFAULT 'Aguardando Aprovacao'
        CHECK (status IN ('Aguardando Aprovacao', 'Na Banca', 'Fundição', 'Acabamento', 'Pronto', 'Entregue')),

    CONSTRAINT fk_os_cliente FOREIGN KEY (idCliente) REFERENCES Cliente (idCliente),
    CONSTRAINT fk_os_tipo FOREIGN KEY (idTipoServico) REFERENCES CatalogoServico (idTipoServico)
);

-- ============================================================
-- 1. CADASTRANDO OS CLIENTES (HUGO, ALVARO E ANNE)
-- ============================================================
INSERT INTO Cliente (nome, cpf, email, telefone, endereco) VALUES
('Hugo Feitosa', '111.222.333-44', 'hugo.feitosa@email.com', '(83) 99911-1111', 'Rua das Pedras, 100, Centro, Esperança-PB'),
('Alvaro Magnum', '222.333.444-55', 'alvaro.magnum@email.com', '(83) 98822-2222', 'Av. Campina Grande, 500, Esperança-PB'),
('Anne Silva', '333.444.555-66', 'anne.silva@email.com', '(83) 97733-3333', 'Rua do Sol, 45, Esperança-PB');

-- ============================================================
-- 2. CADASTRANDO PRODUTOS (O ESTOQUE DA LOJA)
-- ============================================================
INSERT INTO Produto (nome, metal, tipo, precoVenda, estoque) VALUES
('Corrente Veneziana 60cm', 'Prata 925', 'Colar', 120.00, 15),
('Anel Solitário Zircônia', 'Ouro 18k', 'Anel', 1850.00, 3),
('Pulseira Grumet 5mm', 'Prata 925', 'Pulseira', 250.00, 8),
('Brinco Argola Pequena', 'Ouro 18k', 'Brinco', 680.00, 5);

-- ============================================================
-- 3. CADASTRANDO O CATÁLOGO DE SERVIÇOS (TABELA DE PREÇOS DA BANCA)
-- ============================================================
INSERT INTO CatalogoServico (nomeServico, precoBase, prazoMedioDias) VALUES
('Solda em Prata', 30.00, 2),        -- id 1
('Solda em Ouro', 60.00, 2),         -- id 2
('Polimento e Limpeza', 40.00, 1),   -- id 3
('Fabricação de Aliança', 1500.00, 10), -- id 4
('Cravação de Pedra', 80.00, 3);     -- id 5

-- ============================================================
-- 4. CENÁRIOS DE USO (VENDAS E SERVIÇOS)
-- ============================================================

-- CENÁRIO A: HUGO FAZ UMA COMPRA DE VAREJO
-- O Hugo foi na loja e comprou uma Corrente de Prata e uma Pulseira para presente.
-- Passo 1: Criar o Pedido
INSERT INTO PedidoVenda (idCliente, valorTotal, status)
VALUES (1, 370.00, 'Pago'); -- Cliente 1 é o Hugo. Total = 120 (corrente) + 250 (pulseira)

-- Passo 2: Inserir os Itens do Pedido (O ID do pedido provavelmente é 1)
INSERT INTO ItensPedido (idPedido, idProduto, quantidade, precoUnitario) VALUES
(1, 1, 1, 120.00), -- 1 Corrente Veneziana
(1, 3, 1, 250.00); -- 1 Pulseira Grumet

-- ------------------------------------------------------------

-- CENÁRIO B: ALVARO SOLICITA UM CONSERTO (REPARO)
-- O Alvaro quebrou a corrente dele e levou para soldar.
INSERT INTO OrdemServico
(idCliente, idTipoServico, natureza, descricaoPeca, observacoes, valorOrcamento, status, previsaoEntrega)
VALUES
(2, 2, 'Reparo', 'Corrente Cartier Ouro', 'Solda em dois pontos perto do fecho', 60.00, 'Na Banca', '2026-02-05');
-- Cliente 2 (Alvaro), Serviço 2 (Solda Ouro).

-- ------------------------------------------------------------

-- CENÁRIO C: ANNE FAZ UMA ENCOMENDA (FABRICAÇÃO)
-- A Anne vai casar e pediu para fabricar um par de alianças personalizado.
INSERT INTO OrdemServico
(idCliente, idTipoServico, natureza, descricaoPeca, observacoes, valorOrcamento, status, previsaoEntrega)
VALUES
(3, 4, 'Encomenda', 'Par de Alianças 8mm Abaulada', 'Gravação: Anne & Marcos 12/12/26. Ouro fosco.', 3200.00, 'Fundição', '2026-02-15');
-- Cliente 3 (Anne), Serviço 4 (Fabricação). Note que o orçamento (3200) pode ser diferente do preço base do catálogo (1500) pois depende do peso do ouro.

-- ------------------------------------------------------------

-- CENÁRIO D: HUGO VOLTA PARA UM SERVIÇO RÁPIDO
-- O Hugo achou que a aliança dele estava sem brilho e pediu um polimento.
INSERT INTO OrdemServico
(idCliente, idTipoServico, natureza, descricaoPeca, observacoes, valorOrcamento, status, dataConclusao)
VALUES
(1, 3, 'Reparo', 'Aliança antiga de moeda', 'Cliente aguardou na loja', 40.00, 'Entregue', NOW());
-- Cliente 1 (Hugo), Serviço 3 (Polimento), Status já entregue.
