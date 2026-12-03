INSERT INTO organizador (id_organizador, nome, tipo, cpf_cnpj, email, telefone) VALUES
(1, 'Produtora Estrela Cultural Ltda', 'Pessoa Jurídica', '12345678000190', 'contato@estrelacultural.com.br', '1144445555'),
(2, 'Carlos Eduardo Menezes',          'Pessoa Física',   '11122233396',    'carlos.menezes@email.com',       '11998877001'),
(3, 'Instituto Conecta Educação',      'Pessoa Jurídica', '98765432000110', 'eventos@institutoconecta.org',   '1133336666'),
(4, 'Ana Beatriz Fontes',              'Pessoa Física',   '55566677788',    'ana.fontes@email.com',           '11997766002');


INSERT INTO local_evento (id_local, nome, endereco, numero, bairro, cidade, estado, cep, capacidade_maxima) VALUES
(1, 'Teatro Municipal de Mogi',         'Avenida Voluntário Fernando Pinheiro Franco', '100',  'Centro',          'Mogi das Cruzes', 'SP', '08780-911', 500),
(2, 'Arena Tietê',                      'Avenida Marginal Tietê',                      '2500', 'Vila Maria',      'São Paulo',       'SP', '02121-000', 2000),
(3, 'Auditório Central Univ. Paulista', 'Rua das Acácias',                             '350',  'Jardim Santista', 'Mogi das Cruzes', 'SP', '08730-200', 300),
(4, 'Parque do Povo',                   'Avenida Brasil',                              's/n',  'Taquaral',        'Campinas',        'SP', '13076-000', 5000),
(5, 'Espaço Villa Garden',              'Rua das Palmeiras',                           '78',   'Vila Oliveira',   'Mogi das Cruzes', 'SP', '08735-100', 150);


INSERT INTO evento (id_evento, id_organizador, id_local, categoria, titulo, descricao, data_inicio, data_fim, status) VALUES
(1, 1, 2, 'Show', 'Festival Rock na Praça',
     'Festival com bandas nacionais de rock e pop rock.',
     CURDATE() + INTERVAL 30 DAY + INTERVAL 19 HOUR, CURDATE() + INTERVAL 30 DAY + INTERVAL 23 HOUR, 'Agendado'),
(2, 3, 3, 'Workshop', 'Workshop de Python para Iniciantes',
     'Oficina prática de lógica de programação com Python.',
     CURDATE() + INTERVAL 15 DAY + INTERVAL 9 HOUR,  CURDATE() + INTERVAL 15 DAY + INTERVAL 17 HOUR, 'Agendado'),
(3, 3, 3, 'Palestra', 'Palestra: O Futuro da Inteligência Artificial',
     'Debate sobre os impactos da IA no mercado de trabalho.',
     CURDATE() + INTERVAL 10 DAY + INTERVAL 19 HOUR, CURDATE() + INTERVAL 10 DAY + INTERVAL 21 HOUR, 'Agendado'),
(4, 4, 4, 'Esporte', 'Maratona Cidade Viva 10K',
     'Corrida de rua de 10 km com kit do atleta.',
     CURDATE() + INTERVAL 45 DAY + INTERVAL 6 HOUR,  CURDATE() + INTERVAL 45 DAY + INTERVAL 11 HOUR, 'Agendado'),
(5, 1, 1, 'Show', 'Noite de Jazz e Blues',
     'Apresentação de jazz e blues ao vivo com mesas.',
     CURDATE() - INTERVAL 20 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 20 DAY + INTERVAL 23 HOUR, 'Encerrado'),
(6, 2, 1, 'Outro', 'Peça: A Última Estação',
     'Drama teatral em um ato.',
     CURDATE() - INTERVAL 40 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 40 DAY + INTERVAL 22 HOUR, 'Encerrado'),
(7, 3, 2, 'Acadêmico', 'Congresso de Tecnologia Mogi Tech',
     'Congresso de dois dias com palestras e trilhas técnicas.',
     CURDATE() - INTERVAL 1 DAY + INTERVAL 8 HOUR,   CURDATE() + INTERVAL 1 DAY + INTERVAL 18 HOUR, 'Em Andamento'),
(8, 2, 5, 'Workshop', 'Workshop de Fotografia Urbana',
     'Oficina de fotografia de rua com saída a campo.',
     CURDATE() + INTERVAL 20 DAY + INTERVAL 14 HOUR, CURDATE() + INTERVAL 20 DAY + INTERVAL 18 HOUR, 'Agendado'),
(9, 1, 2, 'Show', 'Show Sertanejo Universitário',
     'Show cancelado por indisponibilidade da atração principal.',
     CURDATE() + INTERVAL 60 DAY + INTERVAL 21 HOUR, CURDATE() + INTERVAL 61 DAY + INTERVAL 2 HOUR,  'Cancelado'),
(10, 4, 5, 'Esporte', 'Torneio de Xadrez Aberto',
     'Torneio aberto com premiação para as três primeiras colocações.',
     CURDATE() - INTERVAL 10 DAY + INTERVAL 9 HOUR,  CURDATE() - INTERVAL 10 DAY + INTERVAL 18 HOUR, 'Encerrado'),
(11, 2, 1, 'Show', 'Stand-up Noite de Risadas',
     'Espetáculo de comédia stand-up com três comediantes.',
     CURDATE() + INTERVAL 5 DAY + INTERVAL 21 HOUR,  CURDATE() + INTERVAL 5 DAY + INTERVAL 23 HOUR, 'Agendado');


INSERT INTO lote_ingresso (id_lote, id_evento, nome_lote, preco_unitario, qtd_total, qtd_disponivel, inicio_venda, fim_venda) VALUES
-- Evento 1 (local 2, cap. 2000): 1000 ingressos
(1,  1, '1º Lote Pista',            80.00,  500, 500, CURDATE() - INTERVAL 20 DAY, CURDATE() + INTERVAL 30 DAY + INTERVAL 19 HOUR),
(2,  1, 'Lote VIP',                250.00,  200, 200, CURDATE() - INTERVAL 20 DAY, CURDATE() + INTERVAL 30 DAY + INTERVAL 19 HOUR),
(3,  1, 'Meia-Entrada',             40.00,  300, 300, CURDATE() - INTERVAL 20 DAY, CURDATE() + INTERVAL 30 DAY + INTERVAL 19 HOUR),
-- Evento 2 (local 3, cap. 300)
(4,  2, 'Lote Único Presencial',   120.00,   60,  60, CURDATE() - INTERVAL 20 DAY, CURDATE() + INTERVAL 15 DAY + INTERVAL 9 HOUR),
(5,  2, 'Lote Estudante',           60.00,   40,  40, CURDATE() - INTERVAL 30 DAY, NOW() - INTERVAL 2 DAY),   -- venda já encerrada
-- Evento 3 (local 3, cap. 300)
(6,  3, 'Entrada Solidária',        30.00,  150, 150, CURDATE() - INTERVAL 10 DAY, CURDATE() + INTERVAL 10 DAY + INTERVAL 19 HOUR),
(7,  3, 'Acesso Premium',           90.00,   50,  50, CURDATE() - INTERVAL 10 DAY, CURDATE() + INTERVAL 10 DAY + INTERVAL 19 HOUR),
-- Evento 4 (local 4, cap. 5000)
(8,  4, 'Kit Corrida 10K',         150.00,  800, 800, CURDATE() - INTERVAL 5 DAY,  CURDATE() + INTERVAL 45 DAY + INTERVAL 6 HOUR),
(9,  4, 'Kit Corrida Meia-Entrada', 75.00,  200, 200, CURDATE() - INTERVAL 5 DAY,  CURDATE() + INTERVAL 45 DAY + INTERVAL 6 HOUR),
-- Evento 5 (local 1, cap. 500)
(10, 5, 'Pista Jazz',               60.00,  200, 200, CURDATE() - INTERVAL 60 DAY, CURDATE() - INTERVAL 20 DAY + INTERVAL 20 HOUR),
(11, 5, 'Mesa VIP',                180.00,   50,  50, CURDATE() - INTERVAL 60 DAY, CURDATE() - INTERVAL 20 DAY + INTERVAL 20 HOUR),
-- Evento 6 (local 1, cap. 500)
(12, 6, 'Plateia',                  70.00,  250, 250, CURDATE() - INTERVAL 70 DAY, CURDATE() - INTERVAL 40 DAY + INTERVAL 20 HOUR),
(13, 6, 'Meia-Entrada',             35.00,  100, 100, CURDATE() - INTERVAL 70 DAY, CURDATE() - INTERVAL 40 DAY + INTERVAL 20 HOUR),
-- Evento 7 (local 2, cap. 2000)
(14, 7, 'Passe Dois Dias',         300.00,  400, 400, CURDATE() - INTERVAL 30 DAY, CURDATE() + INTERVAL 1 DAY + INTERVAL 18 HOUR),
(15, 7, 'Passe Estudante',         150.00,  200, 200, CURDATE() - INTERVAL 30 DAY, CURDATE() + INTERVAL 1 DAY + INTERVAL 18 HOUR),
-- Evento 8 (local 5, cap. 150): lote pequeno, será esgotado
(16, 8, 'Lote Único',              220.00,    5,   5, CURDATE() - INTERVAL 15 DAY, CURDATE() + INTERVAL 20 DAY + INTERVAL 14 HOUR),
-- Evento 9 (cancelado)
(17, 9, 'Pista',                   100.00,  600, 600, CURDATE() - INTERVAL 10 DAY, CURDATE() + INTERVAL 60 DAY + INTERVAL 21 HOUR),
-- Evento 10 (local 5, cap. 150)
(18, 10,'Inscrição Geral',          40.00,   60,  60, CURDATE() - INTERVAL 40 DAY, CURDATE() - INTERVAL 10 DAY + INTERVAL 9 HOUR),
-- Evento 11 (local 1, cap. 500)
(19, 11,'Plateia',                  90.00,  200, 200, CURDATE() - INTERVAL 25 DAY, CURDATE() + INTERVAL 5 DAY + INTERVAL 21 HOUR),
(20, 11,'Meia-Entrada',             45.00,   80,  80, CURDATE() - INTERVAL 25 DAY, CURDATE() + INTERVAL 5 DAY + INTERVAL 21 HOUR);


INSERT INTO participante (id_participante, nome, cpf, email, telefone) VALUES
(1,  'Lucas Almeida Souza',     '32165498701', 'lucas.souza@email.com',      '11981110001'),
(2,  'Mariana Costa Ribeiro',   '45678912302', 'mariana.ribeiro@email.com',  '11981110002'),
(3,  'Rafael Oliveira Lima',    '78945612303', 'rafael.lima@email.com',      '11981110003'),
(4,  'Camila Fernandes Dias',   '15935748604', 'camila.dias@email.com',      '11981110004'),
(5,  'Bruno Henrique Martins',  '95135785205', 'bruno.martins@email.com',    '11981110005'),
(6,  'Juliana Pereira Santos',  '85274196306', 'juliana.santos@email.com',   '11981110006'),
(7,  'Felipe Gomes Barbosa',    '74185296307', 'felipe.barbosa@email.com',   '11981110007'),
(8,  'Larissa Moura Cardoso',   '36925814708', 'larissa.cardoso@email.com',  '11981110008'),
(9,  'Thiago Araújo Nunes',     '14725836909', 'thiago.nunes@email.com',     '11981110009'),
(10, 'Patrícia Vieira Rocha',   '25836914710', 'patricia.rocha@email.com',   '11981110010'),
(11, 'Gustavo Teixeira Alves',  '96385274111', 'gustavo.alves@email.com',    '11981110011'),
(12, 'Fernanda Lopes Carvalho', '85296374112', 'fernanda.carvalho@email.com','11981110012');


INSERT INTO pedido (id_pedido, id_participante, data_pedido, status) VALUES
(1,  1,  NOW() - INTERVAL 30 DAY, 'Pago'),
(2,  2,  NOW() - INTERVAL 28 DAY, 'Pago'),
(3,  3,  NOW() - INTERVAL 50 DAY, 'Pago'),
(4,  4,  NOW() - INTERVAL 45 DAY, 'Pago'),
(5,  5,  NOW() - INTERVAL 12 DAY, 'Pago'),
(6,  1,  NOW() - INTERVAL 5 DAY,  'Pago'),
(7,  6,  NOW() - INTERVAL 4 DAY,  'Pago'),
(8,  7,  NOW() - INTERVAL 1 DAY,  'Pendente'),
(9,  8,  NOW() - INTERVAL 10 DAY, 'Cancelado'),
(10, 9,  NOW() - INTERVAL 3 DAY,  'Pago'),
(11, 3,  NOW() - INTERVAL 2 DAY,  'Pago'),
(12, 2,  NOW() - INTERVAL 15 DAY, 'Estornado'),
(13, 4,  NOW() - INTERVAL 6 DAY,  'Pago'),
(14, 5,  NOW() - INTERVAL 1 DAY,  'Pendente'),
(15, 6,  NOW() - INTERVAL 9 DAY,  'Pago');


INSERT INTO item_pedido (id_pedido, id_lote, quantidade, preco_unitario) VALUES
(1,  10, 2,  60.00),
(2,  11, 1, 180.00),
(2,  10, 1,  60.00),
(3,  12, 2,  70.00),
(4,  13, 1,  35.00),
(5,  18, 1,  40.00),
(6,  1,  2,  80.00),
(6,  2,  1, 250.00),
(7,  1,  4,  80.00),
(7,  4,  1, 120.00),
(8,  6,  2,  30.00),
(8,  7,  1,  90.00),
(9,  14, 1, 300.00),
(10, 14, 2, 300.00),
(11, 16, 5, 220.00),
(12, 11, 1, 180.00),
(13, 19, 2,  90.00),
(13, 20, 1,  45.00),
(14, 2,  1, 250.00),
(15, 5,  2,  60.00);


UPDATE pedido p
JOIN (
    SELECT id_pedido, SUM(quantidade * preco_unitario) AS total
    FROM item_pedido
    GROUP BY id_pedido
) t ON t.id_pedido = p.id_pedido
SET p.valor_total  = t.total,
    p.taxa_servico = ROUND(t.total * IF(t.total <= 200, 0.10, 0.08), 2);


INSERT INTO pagamento (id_pedido, metodo, data_confirmacao, valor_liquidado) VALUES
(1,  'PIX',               NOW() - INTERVAL 30 DAY + INTERVAL 5 MINUTE,  120.00),
(2,  'Cartão de Crédito', NOW() - INTERVAL 28 DAY + INTERVAL 10 MINUTE, 240.00),
(3,  'Boleto',            NOW() - INTERVAL 49 DAY,                      140.00),
(4,  'PIX',               NOW() - INTERVAL 45 DAY + INTERVAL 2 MINUTE,   35.00),
(5,  'PIX',               NOW() - INTERVAL 12 DAY + INTERVAL 1 MINUTE,   40.00),
(6,  'Cartão de Crédito', NOW() - INTERVAL 5 DAY + INTERVAL 7 MINUTE,   410.00),
(7,  'Cartão de Crédito', NOW() - INTERVAL 4 DAY + INTERVAL 3 MINUTE,   440.00),
(10, 'PIX',               NOW() - INTERVAL 3 DAY + INTERVAL 4 MINUTE,   600.00),
(11, 'Cartão de Crédito', NOW() - INTERVAL 2 DAY + INTERVAL 6 MINUTE,  1100.00),
(12, 'PIX',               NOW() - INTERVAL 15 DAY + INTERVAL 2 MINUTE,  180.00),
(13, 'PIX',               NOW() - INTERVAL 6 DAY + INTERVAL 1 MINUTE,   225.00),
(15, 'Boleto',            NOW() - INTERVAL 8 DAY,                       120.00);


UPDATE lote_ingresso l
LEFT JOIN (
    SELECT ip.id_lote, SUM(ip.quantidade) AS vendidos
    FROM item_pedido ip
    JOIN pedido p ON p.id_pedido = ip.id_pedido
    WHERE p.status NOT IN ('Cancelado', 'Estornado')
    GROUP BY ip.id_lote
) v ON v.id_lote = l.id_lote
SET l.qtd_disponivel = l.qtd_total - COALESCE(v.vendidos, 0);


SELECT 'organizador' AS tabela, COUNT(*) AS registros FROM organizador
UNION ALL SELECT 'local_evento',  COUNT(*) FROM local_evento
UNION ALL SELECT 'evento',        COUNT(*) FROM evento
UNION ALL SELECT 'lote_ingresso', COUNT(*) FROM lote_ingresso
UNION ALL SELECT 'participante',  COUNT(*) FROM participante
UNION ALL SELECT 'pedido',        COUNT(*) FROM pedido
UNION ALL SELECT 'item_pedido',   COUNT(*) FROM item_pedido
UNION ALL SELECT 'pagamento',     COUNT(*) FROM pagamento;


-- UPDATE e DELETE mostrando integridade referencial --

-- UPDATE 1: prorroga a venda do lote da maratona do evento 4. --
UPDATE lote_ingresso
SET fim_venda = fim_venda + INTERVAL 1 DAY
WHERE id_lote = 8;

-- UPDATE 2:dá erro ao tentar apontar um item para um lote inexistente --
UPDATE item_pedido
SET id_lote = 9999
WHERE id_item = 1;

-- DELETE 1: dá erro porque o evento 1 possui lotes vinculados;
DELETE FROM evento
WHERE id_evento = 1;

-- DELETE 2: o participante 10 pode ser excluído sem violar nenhuma FK porque não possui pedidos --
DELETE FROM participante
WHERE id_participante = 10;
