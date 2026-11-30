DELIMITER $$


CREATE FUNCTION fn_calcular_taxa_servico(
    valor_base DECIMAL(10,2)
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE taxa DECIMAL(10,2);

    IF valor_base <= 200 THEN
        SET taxa = valor_base * 0.10;
    ELSE
        SET taxa = valor_base * 0.08;
    END IF;

    RETURN taxa;
END$$


CREATE FUNCTION fn_lotacao_percentual_evento(
    p_id_evento INT
)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    DECLARE total_vendido INT DEFAULT 0;
    DECLARE capacidade INT DEFAULT 0;

    SELECT COALESCE(SUM(ip.quantidade), 0)
    INTO total_vendido
    FROM item_pedido ip
    INNER JOIN lote_ingresso li
        ON ip.id_lote = li.id_lote
    INNER JOIN pedido p
        ON ip.id_pedido = p.id_pedido
    WHERE li.id_evento = p_id_evento
      AND p.status = 'Pago';

    SELECT le.capacidade_maxima
    INTO capacidade
    FROM evento e
    INNER JOIN local_evento le
        ON e.id_local = le.id_local
    WHERE e.id_evento = p_id_evento;

    IF capacidade = 0 THEN
        RETURN 0;
    END IF;

    RETURN (total_vendido / capacidade) * 100;
END$$


CREATE TRIGGER trg_validar_capacidade_lote_insert
BEFORE INSERT ON lote_ingresso
FOR EACH ROW
BEGIN
    DECLARE capacidade INT;
    DECLARE total_lotes INT;

    SELECT le.capacidade_maxima
    INTO capacidade
    FROM evento e
    INNER JOIN local_evento le
        ON e.id_local = le.id_local
    WHERE e.id_evento = NEW.id_evento;

    SELECT COALESCE(SUM(qtd_total), 0)
    INTO total_lotes
    FROM lote_ingresso
    WHERE id_evento = NEW.id_evento;

    IF total_lotes + NEW.qtd_total > capacidade THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Quantidade de ingressos ultrapassa a capacidade do local';
    END IF;
END$$


CREATE TRIGGER trg_validar_capacidade_lote_update
BEFORE UPDATE ON lote_ingresso
FOR EACH ROW
BEGIN
    DECLARE capacidade INT;
    DECLARE total_lotes INT;

    SELECT le.capacidade_maxima
    INTO capacidade
    FROM evento e
    INNER JOIN local_evento le
        ON e.id_local = le.id_local
    WHERE e.id_evento = NEW.id_evento;

    SELECT COALESCE(SUM(qtd_total), 0)
    INTO total_lotes
    FROM lote_ingresso
    WHERE id_evento = NEW.id_evento
      AND id_lote <> OLD.id_lote;

    IF total_lotes + NEW.qtd_total > capacidade THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Quantidade de ingressos ultrapassa a capacidade do local';
    END IF;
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
    IF OLD.preco_unitario <> NEW.preco_unitario THEN
        INSERT INTO log_alteracao_preco
        (
            id_lote,
            preco_antigo,
            preco_novo,
            usuario_alteracao
        )
        VALUES
        (
            NEW.id_lote,
            OLD.preco_unitario,
            NEW.preco_unitario,
            CURRENT_USER()
        );
    END IF;
END$$


CREATE PROCEDURE sp_registrar_item_pedido(
    IN p_id_pedido INT,
    IN p_id_lote INT,
    IN p_quantidade INT
)
BEGIN
    DECLARE v_disponivel INT;
    DECLARE v_preco DECIMAL(10,2);
    DECLARE v_inicio DATETIME;
    DECLARE v_fim DATETIME;
    DECLARE v_status VARCHAR(20);
    DECLARE v_valor DECIMAL(10,2);
    DECLARE v_taxa DECIMAL(10,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_quantidade <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'A quantidade deve ser maior que zero';
    END IF;

    SELECT status
    INTO v_status
    FROM pedido
    WHERE id_pedido = p_id_pedido
    FOR UPDATE;

    IF v_status <> 'Pendente' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'O pedido precisa estar pendente';
    END IF;

    SELECT qtd_disponivel, preco_unitario, inicio_venda, fim_venda
    INTO v_disponivel, v_preco, v_inicio, v_fim
    FROM lote_ingresso
    WHERE id_lote = p_id_lote
    FOR UPDATE;

    IF NOW() < v_inicio OR NOW() > v_fim THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lote fora do periodo de venda';
    END IF;

    IF v_disponivel < p_quantidade THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Estoque insuficiente';
    END IF;

    SET v_valor = v_preco * p_quantidade;
    SET v_taxa = fn_calcular_taxa_servico(v_valor);

    INSERT INTO item_pedido
    (id_pedido, id_lote, quantidade, preco_unitario)
    VALUES
    (p_id_pedido, p_id_lote, p_quantidade, v_preco);

    UPDATE pedido
    SET valor_total = valor_total + v_valor + v_taxa,
        taxa_servico = taxa_servico + v_taxa
    WHERE id_pedido = p_id_pedido;

    COMMIT;
END$$


CREATE PROCEDURE sp_cancelar_pedido(
    IN p_id_pedido INT
)
BEGIN
    DECLARE v_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT status
    INTO v_status
    FROM pedido
    WHERE id_pedido = p_id_pedido
    FOR UPDATE;

    IF v_status = 'Cancelado' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Pedido ja cancelado';
    END IF;

    UPDATE lote_ingresso li
    INNER JOIN (
        SELECT id_lote, SUM(quantidade) AS total
        FROM item_pedido
        WHERE id_pedido = p_id_pedido
        GROUP BY id_lote
    ) itens
        ON li.id_lote = itens.id_lote
    SET li.qtd_disponivel = li.qtd_disponivel + itens.total;

    UPDATE pedido
    SET status = 'Cancelado'
    WHERE id_pedido = p_id_pedido;

    COMMIT;
END$$

DELIMITER ;


CREATE OR REPLACE VIEW vw_resumo_financeiro_eventos AS
SELECT
    e.id_evento,
    e.titulo AS evento,
    o.nome AS organizador,
    COALESCE(SUM(
        CASE
            WHEN p.status = 'Pago' THEN ip.quantidade
            ELSE 0
        END
    ), 0) AS ingressos_vendidos,
    COALESCE(SUM(
        CASE
            WHEN p.status = 'Pago'
            THEN ip.quantidade * ip.preco_unitario
            ELSE 0
        END
    ), 0) AS receita_bruta,
    COALESCE(SUM(
        CASE
            WHEN p.status = 'Pago'
            THEN ip.quantidade * ip.preco_unitario
            ELSE 0
        END
    ), 0)
    -
    COALESCE(SUM(
        CASE
            WHEN p.status = 'Pago'
            THEN fn_calcular_taxa_servico(
                ip.quantidade * ip.preco_unitario
            )
            ELSE 0
        END
    ), 0) AS receita_liquida
FROM evento e
INNER JOIN organizador o
    ON e.id_organizador = o.id_organizador
LEFT JOIN lote_ingresso li
    ON e.id_evento = li.id_evento
LEFT JOIN item_pedido ip
    ON li.id_lote = ip.id_lote
LEFT JOIN pedido p
    ON ip.id_pedido = p.id_pedido
GROUP BY
    e.id_evento,
    e.titulo,
    o.nome;


CREATE OR REPLACE VIEW vw_detalhe_ingressos_participante AS
SELECT
    pa.id_participante,
    pa.nome AS participante,
    pa.cpf,
    pa.email,
    e.titulo AS evento,
    li.nome_lote AS lote,
    ip.quantidade,
    ip.preco_unitario,
    p.id_pedido,
    p.status AS status_pedido
FROM participante pa
INNER JOIN pedido p
    ON pa.id_participante = p.id_participante
INNER JOIN item_pedido ip
    ON p.id_pedido = ip.id_pedido
INNER JOIN lote_ingresso li
    ON ip.id_lote = li.id_lote
INNER JOIN evento e
    ON li.id_evento = e.id_evento;
