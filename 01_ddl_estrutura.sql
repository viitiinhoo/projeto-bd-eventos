CREATE DATABASE plataforma_eventos
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_unicode_ci;

USE plataforma_eventos;

CREATE TABLE organizador (
    id_organizador INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    tipo ENUM('Pessoa Física', 'Pessoa Jurídica') NOT NULL,
    cpf_cnpj VARCHAR(18) NOT NULL UNIQUE,
    email VARCHAR(120) NOT NULL UNIQUE,
    telefone VARCHAR(20),
    data_cadastro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) DEFAULT CHARSET=utf8mb4;

CREATE TABLE local_evento (
    id_local INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    endereco VARCHAR(150) NOT NULL,
    numero VARCHAR(10) NOT NULL,
    bairro VARCHAR(80) NOT NULL,
    cidade VARCHAR(80) NOT NULL,
    estado CHAR(2) NOT NULL,
    cep VARCHAR(9) NOT NULL,
    capacidade_maxima INT NOT NULL,

    CONSTRAINT chk_capacidade_local
        CHECK (capacidade_maxima > 0)
) DEFAULT CHARSET=utf8mb4;

CREATE TABLE evento (
    id_evento INT AUTO_INCREMENT PRIMARY KEY,
    id_organizador INT NOT NULL,
    id_local INT NOT NULL,
    titulo VARCHAR(150) NOT NULL,
    descricao TEXT,
    categoria ENUM('Show', 'Workshop', 'Palestra', 'Esporte', 'Festival', 'Acadêmico', 'Outro') NOT NULL,
    data_inicio DATETIME NOT NULL,
    data_fim DATETIME NOT NULL,
    status ENUM('Agendado', 'Em Andamento', 'Encerrado', 'Cancelado') NOT NULL DEFAULT 'Agendado',
    data_cadastro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_evento_organizador
        FOREIGN KEY (id_organizador)
        REFERENCES organizador(id_organizador),

    CONSTRAINT fk_evento_local
        FOREIGN KEY (id_local)
        REFERENCES local_evento(id_local),

    CONSTRAINT chk_evento_datas
        CHECK (data_fim > data_inicio)
) DEFAULT CHARSET=utf8mb4;

CREATE TABLE lote_ingresso (
    id_lote INT AUTO_INCREMENT PRIMARY KEY,
    id_evento INT NOT NULL,
    nome_lote VARCHAR(100) NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,
    qtd_total INT NOT NULL,
    qtd_disponivel INT NOT NULL,
    inicio_venda DATETIME NOT NULL,
    fim_venda DATETIME NOT NULL,

    CONSTRAINT fk_lote_evento
        FOREIGN KEY (id_evento)
        REFERENCES evento(id_evento),

    CONSTRAINT chk_lote_preco
        CHECK (preco_unitario >= 0),

    CONSTRAINT chk_lote_quantidade
        CHECK (
            qtd_total > 0
            AND qtd_disponivel >= 0
            AND qtd_disponivel <= qtd_total
        ),

    CONSTRAINT chk_lote_periodo
        CHECK (fim_venda > inicio_venda)
) DEFAULT CHARSET=utf8mb4;

CREATE TABLE participante (
    id_participante INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    cpf VARCHAR(14) NOT NULL UNIQUE,
    email VARCHAR(120) NOT NULL UNIQUE,
    telefone VARCHAR(20),
    data_cadastro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) DEFAULT CHARSET=utf8mb4;

CREATE TABLE pedido (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_participante INT NOT NULL,
    data_pedido DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status ENUM('Pendente', 'Pago', 'Cancelado', 'Estornado') NOT NULL DEFAULT 'Pendente',
    valor_total DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    taxa_servico DECIMAL(10,2) NOT NULL DEFAULT 0.00,

    CONSTRAINT fk_pedido_participante
        FOREIGN KEY (id_participante)
        REFERENCES participante(id_participante),

    CONSTRAINT chk_pedido_valores
        CHECK (valor_total >= 0 AND taxa_servico >= 0)
) DEFAULT CHARSET=utf8mb4;

CREATE TABLE item_pedido (
    id_item INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_lote INT NOT NULL,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,

    CONSTRAINT fk_item_pedido
        FOREIGN KEY (id_pedido)
        REFERENCES pedido(id_pedido),

    CONSTRAINT fk_item_lote
        FOREIGN KEY (id_lote)
        REFERENCES lote_ingresso(id_lote),

    CONSTRAINT chk_item_quantidade
        CHECK (quantidade > 0),

    CONSTRAINT chk_item_preco
        CHECK (preco_unitario >= 0)
) DEFAULT CHARSET=utf8mb4;

CREATE TABLE pagamento (
    id_pagamento INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL UNIQUE,
    metodo ENUM('PIX', 'Cartão de Crédito', 'Boleto') NOT NULL,
    data_confirmacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    valor_liquidado DECIMAL(10,2) NOT NULL,

    CONSTRAINT fk_pagamento_pedido
        FOREIGN KEY (id_pedido)
        REFERENCES pedido(id_pedido),

    CONSTRAINT chk_pagamento_valor
        CHECK (valor_liquidado >= 0)
) DEFAULT CHARSET=utf8mb4;

CREATE TABLE log_alteracao_preco (
    id_log INT AUTO_INCREMENT PRIMARY KEY,
    id_lote INT NOT NULL,
    preco_antigo DECIMAL(10,2) NOT NULL,
    preco_novo DECIMAL(10,2) NOT NULL,
    usuario_alteracao VARCHAR(100) NOT NULL,
    data_alteracao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_log_lote
        FOREIGN KEY (id_lote)
        REFERENCES lote_ingresso(id_lote)
) DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_evento_data_status
    ON evento(data_inicio, status);

CREATE INDEX idx_lote_evento_periodo
    ON lote_ingresso(id_evento, inicio_venda, fim_venda);

CREATE INDEX idx_pedido_participante_status
    ON pedido(id_participante, status);

CREATE INDEX idx_item_lote_pedido
    ON item_pedido(id_lote, id_pedido);

SHOW TABLES;
 
