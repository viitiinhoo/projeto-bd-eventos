INSERT INTO organizador
(nome, tipo, cpf_cnpj, email, telefone)
VALUES
('Carlos Mendes', 'Pessoa Física', '123.456.789-01', 'carlos@email.com', '11990000001'),
('Eventos Brasil Ltda', 'Pessoa Jurídica', '12.345.678/0001-90', 'contato@eventosbrasil.com', '11990000002'),
('Ana Souza', 'Pessoa Física', '234.567.890-12', 'ana@email.com', '11990000003');

INSERT INTO local_evento
(nome, endereco, numero, bairro, cidade, estado, cep, capacidade_maxima)
VALUES
('Espaço Cultural Central', 'Rua das Flores', '100', 'Centro', 'São Paulo', 'SP', '01000-000', 500),
('Auditório UMC', 'Avenida Dr. Cândido Xavier', '200', 'Centro', 'Mogi das Cruzes', 'SP', '08780-000', 300),
('Arena Musical', 'Avenida Brasil', '500', 'Jardim América', 'São Paulo', 'SP', '01400-000', 1000);

INSERT INTO evento
(id_organizador, id_local, titulo, descricao, categoria, data_inicio, data_fim, status)
VALUES
(1, 1, 'Show de Rock', 'Apresentação musical ao vivo', 'Show', '2027-03-10 19:00:00', '2027-03-10 23:00:00', 'Agendado'),
(2, 2, 'Workshop de Tecnologia', 'Workshop sobre desenvolvimento', 'Workshop', '2027-03-15 09:00:00', '2027-03-15 17:00:00', 'Agendado'),
(3, 1, 'Palestra de Carreira', 'Palestra sobre mercado de trabalho', 'Palestra', '2027-04-05 14:00:00', '2027-04-05 18:00:00', 'Agendado'),
(1, 3, 'Festival de Música', 'Festival musical', 'Festival', '2027-04-20 16:00:00', '2027-04-20 23:00:00', 'Agendado'),
(2, 2, 'Semana Acadêmica', 'Evento acadêmico universitário', 'Acadêmico', '2027-05-01 08:00:00', '2027-05-01 18:00:00', 'Agendado'),
(3, 1, 'Campeonato Esportivo', 'Competição esportiva', 'Esporte', '2027-05-10 10:00:00', '2027-05-10 18:00:00', 'Agendado'),
(1, 3, 'Show de Pop', 'Show de música pop', 'Show', '2027-06-01 19:00:00', '2027-06-01 23:00:00', 'Agendado'),
(2, 2, 'Curso de Banco de Dados', 'Curso introdutório de SQL', 'Workshop', '2027-06-15 09:00:00', '2027-06-15 17:00:00', 'Agendado'),
(3, 1, 'Palestra de Inovação', 'Palestra sobre inovação', 'Palestra', '2027-07-01 14:00:00', '2027-07-01 18:00:00', 'Agendado'),
(1, 3, 'Festival de Verão', 'Festival cultural', 'Festival', '2027-07-20 15:00:00', '2027-07-20 23:00:00', 'Agendado');

INSERT INTO lote_ingresso
(id_evento, nome_lote, preco_unitario, qtd_total, qtd_disponivel, inicio_venda, fim_venda)
VALUES
(1, 'Pista', 80.00, 200, 200, '2027-01-01 00:00:00', '2027-03-10 18:00:00'),
(1, 'VIP', 150.00, 100, 100, '2027-01-01 00:00:00', '2027-03-10 18:00:00'),
(2, 'Participante', 50.00, 150, 150, '2027-01-01 00:00:00', '2027-03-15 08:00:00'),
(3, 'Geral', 40.00, 200, 200, '2027-01-01 00:00:00', '2027-04-05 13:00:00'),
(4, 'Pista', 100.00, 500, 500, '2027-01-01 00:00:00', '2027-04-20 15:00:00'),
(5, 'Estudante', 30.00, 200, 200, '2027-01-01 00:00:00', '2027-05-01 07:00:00'),
(6, 'Arquibancada', 60.00, 300, 300, '2027-01-01 00:00:00', '2027-05-10 09:00:00'),
(7, 'Pista', 90.00, 500, 500, '2027-01-01 00:00:00', '2027-06-01 18:00:00'),
(8, 'Aluno', 25.00, 150, 150, '2027-01-01 00:00:00', '2027-06-15 08:00:00'),
(9, 'Geral', 45.00, 200, 200, '2027-01-01 00:00:00', '2027-07-01 13:00:00');

INSERT INTO participante
(nome, cpf, email, telefone)
VALUES
('João Silva', '111.111.111-11', 'joao@email.com', '11981111111'),
('Maria Oliveira', '222.222.222-22', 'maria@email.com', '11982222222'),
('Pedro Santos', '333.333.333-33', 'pedro@email.com', '11983333333'),
('Julia Costa', '444.444.444-44', 'julia@email.com', '11984444444'),
('Lucas Almeida', '555.555.555-55', 'lucas@email.com', '11985555555'),
('Beatriz Lima', '666.666.666-66', 'beatriz@email.com', '11986666666'),
('Gabriel Rocha', '777.777.777-77', 'gabriel@email.com', '11987777777'),
('Camila Ferreira', '888.888.888-88', 'camila@email.com', '11988888888'),
('Rafael Gomes', '999.999.999-99', 'rafael@email.com', '11989999999'),
('Larissa Martins', '000.000.000-00', 'larissa@email.com', '11980000000');

INSERT INTO pedido
(id_participante, status, valor_total, taxa_servico)
VALUES
(1, 'Pendente', 0, 0),
(2, 'Pendente', 0, 0),
(3, 'Pendente', 0, 0),
(4, 'Pendente', 0, 0),
(5, 'Pendente', 0, 0),
(6, 'Pendente', 0, 0),
(7, 'Pendente', 0, 0),
(8, 'Pendente', 0, 0),
(9, 'Pendente', 0, 0),
(10, 'Pendente', 0, 0);

-- COMANDOS UPDATE DEMONSTRATIVOS

UPDATE participante
SET telefone = '11997777777'
WHERE id_participante = 1;

UPDATE evento
SET status = 'Em Andamento'
WHERE id_evento = 1;


-- COMANDOS DELETE DEMONSTRATIVOS

DELETE FROM pedido
WHERE id_pedido = 10;

DELETE FROM participante
WHERE id_participante = 10;