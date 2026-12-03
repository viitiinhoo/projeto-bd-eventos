CREATE VIEW vw_resumo_financeiro_eventos AS
SELECT
    e.id_evento,
    e.titulo AS evento,
    o.nome   AS organizador,
    COALESCE(SUM(CASE WHEN p.status = 'Pago' THEN ip.quantidade END), 0) AS total_ingressos_vendidos,
    COALESCE(SUM(CASE WHEN p.status = 'Pago' THEN (ip.quantidade * ip.preco_unitario) END), 0)   AS receita_bruta,
    ROUND(COALESCE(SUM(CASE WHEN p.status = 'Pago'
            THEN (ip.quantidade * ip.preco_unitario) - ((ip.quantidade * ip.preco_unitario) / NULLIF(p.valor_total, 0)) * p.taxa_servico
        END), 0), 2) AS receita_liquida
FROM evento e
JOIN organizador o        ON o.id_organizador = e.id_organizador
LEFT JOIN lote_ingresso l          ON l.id_evento = e.id_evento
LEFT JOIN item_pedido ip  ON ip.id_lote = l.id_lote
LEFT JOIN pedido p        ON p.id_pedido = ip.id_pedido
GROUP BY e.id_evento, e.titulo, o.nome;


CREATE VIEW vw_detalhe_ingressos_participante AS
SELECT
    pa.id_participante,
    pa.nome        AS participante,
    pa.cpf,
    pa.email,
    p.id_pedido,
    p.data_pedido,
    p.status       AS status_pedido,
    e.titulo       AS evento,
    e.data_inicio  AS data_evento,
    l.nome_lote    AS lote,
    ip.quantidade,
    ip.preco_unitario,
    ip.quantidade * ip.preco_unitario AS subtotal
FROM participante pa
JOIN pedido p       ON p.id_participante = pa.id_participante
JOIN item_pedido ip ON ip.id_pedido = p.id_pedido
JOIN lote_ingresso l         ON l.id_lote = ip.id_lote
JOIN evento e       ON e.id_evento = l.id_evento;

DELIMITER $$


CREATE FUNCTION fn_calcular_taxa_servico(valor_base DECIMAL(10,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    IF valor_base IS NULL OR valor_base <= 0 THEN
        RETURN 0.00;
    ELSEIF valor_base <= 200.00 THEN
        RETURN ROUND(valor_base * 0.10, 2);
    END IF;
    RETURN ROUND(valor_base * 0.08, 2);
END$$


CREATE FUNCTION fn_lotacao_percentual_evento(p_id_evento INT)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    DECLARE v_capacidade INT DEFAULT NULL;
    DECLARE v_vendidos   INT DEFAULT 0;

    SELECT lo.capacidade_maxima
      INTO v_capacidade
      FROM evento e
      JOIN local_evento lo ON lo.id_local = e.id_local
     WHERE e.id_evento = p_id_evento;

    IF v_capacidade IS NULL OR v_capacidade = 0 THEN
        RETURN NULL;
    END IF;

    SELECT COALESCE(SUM(ip.quantidade), 0)
      INTO v_vendidos
      FROM item_pedido ip
      JOIN lote_ingresso l   ON l.id_lote = ip.id_lote
      JOIN pedido p ON p.id_pedido = ip.id_pedido
     WHERE l.id_evento = p_id_evento
       AND p.status IN ('Pendente', 'Pago');

    RETURN ROUND(v_vendidos / v_capacidade * 100, 2);
END$$


CREATE PROCEDURE sp_registrar_item_pedido(
    IN p_id_pedido  INT,
    IN p_id_lote    INT,
    IN p_quantidade INT
)
BEGIN
    DECLARE v_status_pedido VARCHAR(20)   DEFAULT NULL;
    DECLARE v_preco         DECIMAL(10,2) DEFAULT NULL;
    DECLARE v_disponivel    INT           DEFAULT NULL;
    DECLARE v_inicio_venda  DATETIME      DEFAULT NULL;
    DECLARE v_fim_venda     DATETIME      DEFAULT NULL;
    DECLARE v_status_evento VARCHAR(20)   DEFAULT NULL;
    DECLARE v_total_pedido  DECIMAL(10,2) DEFAULT 0;
    DECLARE v_msg           VARCHAR(128);

    IF p_quantidade IS NULL OR p_quantidade <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Quantidade inválida: informe um valor maior que zero.';
    END IF;

    SELECT status INTO v_status_pedido
      FROM pedido
     WHERE id_pedido = p_id_pedido
       FOR UPDATE;

    IF v_status_pedido IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pedido não encontrado.';
    END IF;

    IF v_status_pedido <> 'Pendente' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Só é possível adicionar itens a pedidos com status Pendente.';
    END IF;

    SELECT l.preco_unitario, l.qtd_disponivel, l.inicio_venda,
           l.fim_venda, e.status
      INTO v_preco, v_disponivel, v_inicio_venda, v_fim_venda, v_status_evento
      FROM lote_ingresso l
      JOIN evento e ON e.id_evento = l.id_evento
     WHERE l.id_lote = p_id_lote
       FOR UPDATE;

    IF v_preco IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lote não encontrado.';
    END IF;

    IF v_status_evento IN ('Cancelado', 'Encerrado') THEN
        SET v_msg = CONCAT('Evento com status ', v_status_evento, ': venda não permitida.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    IF NOW() < v_inicio_venda OR NOW() > v_fim_venda THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Lote fora do período de venda.';
    END IF;

    IF v_disponivel < p_quantidade THEN
        SET v_msg = CONCAT('Estoque insuficiente: restam ', v_disponivel, ' ingresso(s) neste lote.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    INSERT INTO item_pedido (id_pedido, id_lote, quantidade, preco_unitario)
    VALUES (p_id_pedido, p_id_lote, p_quantidade, v_preco);

    SELECT COALESCE(SUM(quantidade * preco_unitario), 0)
      INTO v_total_pedido
      FROM item_pedido
     WHERE id_pedido = p_id_pedido;

    UPDATE pedido
       SET valor_total  = v_total_pedido,
           taxa_servico = fn_calcular_taxa_servico(v_total_pedido)
     WHERE id_pedido = p_id_pedido;
END$$


CREATE PROCEDURE sp_cancelar_pedido(IN p_id_pedido INT)
BEGIN
    DECLARE v_status_pedido VARCHAR(20) DEFAULT NULL;

    SELECT status INTO v_status_pedido
      FROM pedido
     WHERE id_pedido = p_id_pedido
       FOR UPDATE;

    IF v_status_pedido IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pedido não encontrado.';
    END IF;

    IF v_status_pedido IN ('Cancelado', 'Estornado') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Pedido já está cancelado ou estornado.';
    END IF;

    UPDATE lote_ingresso l
    JOIN (
        SELECT id_lote, SUM(quantidade) AS qtd
        FROM item_pedido
        WHERE id_pedido = p_id_pedido
        GROUP BY id_lote
    ) x ON x.id_lote = l.id_lote
    SET l.qtd_disponivel = l.qtd_disponivel + x.qtd;

    UPDATE pedido
       SET status = 'Cancelado'
     WHERE id_pedido = p_id_pedido;
END$$


CREATE PROCEDURE sp_pagar_pedido(IN p_id_pedido INT, IN p_metodo VARCHAR(30))
BEGIN
    DECLARE v_status_pedido VARCHAR(20)   DEFAULT NULL;
    DECLARE v_valor_total   DECIMAL(10,2) DEFAULT 0;

    IF p_metodo IS NULL OR p_metodo NOT IN ('PIX', 'Cartão de Crédito', 'Boleto') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Método inválido. Use PIX, Cartão de Crédito ou Boleto.';
    END IF;

    SELECT status, valor_total
      INTO v_status_pedido, v_valor_total
      FROM pedido
     WHERE id_pedido = p_id_pedido
       FOR UPDATE;

    IF v_status_pedido IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pedido não encontrado.';
    END IF;

    IF v_status_pedido <> 'Pendente' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Só é possível pagar pedidos com status Pendente.';
    END IF;

    UPDATE pedido SET status = 'Pago' WHERE id_pedido = p_id_pedido;

    INSERT INTO pagamento (id_pedido, metodo, data_confirmacao, valor_liquidado)
    VALUES (p_id_pedido, p_metodo, NOW(), v_valor_total);
END$$


CREATE TRIGGER trg_atualizar_estoque_apos_venda
AFTER INSERT ON item_pedido
FOR EACH ROW
BEGIN
    UPDATE lote_ingresso
       SET qtd_disponivel = qtd_disponivel - NEW.quantidade
     WHERE id_lote = NEW.id_lote;
END$$


CREATE TRIGGER trg_auditoria_preco_lote
AFTER UPDATE ON lote_ingresso
FOR EACH ROW
BEGIN
    IF NOT (OLD.preco_unitario <=> NEW.preco_unitario) THEN
        INSERT INTO log_alteracao_preco
            (id_lote, preco_antigo, preco_novo, usuario_alteracao, data_alteracao)
        VALUES
            (NEW.id_lote, OLD.preco_unitario, NEW.preco_unitario, CURRENT_USER(), NOW());
    END IF;
END$$


CREATE TRIGGER trg_valida_capacidade_lote_ins
BEFORE INSERT ON lote_ingresso
FOR EACH ROW
BEGIN
    DECLARE v_capacidade INT DEFAULT NULL;
    DECLARE v_soma       INT DEFAULT 0;
    DECLARE v_msg        VARCHAR(128);

    SELECT lo.capacidade_maxima INTO v_capacidade
      FROM evento e
      JOIN local_evento lo ON lo.id_local = e.id_local
     WHERE e.id_evento = NEW.id_evento;

    SELECT COALESCE(SUM(qtd_total), 0) INTO v_soma
      FROM lote_ingresso
     WHERE id_evento = NEW.id_evento;

    IF v_capacidade IS NOT NULL AND (v_soma + NEW.qtd_total) > v_capacidade THEN
        SET v_msg = CONCAT('Capacidade do local excedida: máximo ', v_capacidade,
                           ', já alocados ', v_soma, '.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
END$$


CREATE TRIGGER trg_valida_capacidade_lote_upd
BEFORE UPDATE ON lote_ingresso
FOR EACH ROW
BEGIN
    DECLARE v_capacidade INT DEFAULT NULL;
    DECLARE v_soma       INT DEFAULT 0;
    DECLARE v_msg        VARCHAR(128);

    IF NEW.qtd_total <> OLD.qtd_total OR NEW.id_evento <> OLD.id_evento THEN
        SELECT lo.capacidade_maxima INTO v_capacidade
          FROM evento e
          JOIN local_evento lo ON lo.id_local = e.id_local
         WHERE e.id_evento = NEW.id_evento;

        SELECT COALESCE(SUM(qtd_total), 0) INTO v_soma
          FROM lote_ingresso
         WHERE id_evento = NEW.id_evento
           AND id_lote <> NEW.id_lote;

        IF v_capacidade IS NOT NULL AND (v_soma + NEW.qtd_total) > v_capacidade THEN
            SET v_msg = CONCAT('Capacidade do local excedida: máximo ', v_capacidade,
                               ', já alocados ', v_soma, ' em outros lotes.');
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
        END IF;
    END IF;
END$$

DELIMITER ;

-- Conferindo objetos criados --
SHOW FULL TABLES IN plataforma_eventos WHERE Table_type = 'VIEW';
SHOW FUNCTION STATUS WHERE Db = 'plataforma_eventos';
SHOW PROCEDURE STATUS WHERE Db = 'plataforma_eventos';
SHOW TRIGGERS FROM plataforma_eventos;
