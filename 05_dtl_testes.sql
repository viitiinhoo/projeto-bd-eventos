-- Mostrando estoque dos lotes 1 (Pista), 2 (VIP) e 3 (Meia) --

SELECT id_lote, nome_lote, preco_unitario, qtd_total, qtd_disponivel
FROM lote_ingresso
WHERE id_lote IN (1, 2, 3);

-- TESTE 1 com COMMIT: --
-- Mostrando item inserido, estoque baixando, totais e pagamento --

START TRANSACTION;

INSERT INTO pedido (id_participante) VALUES (11);
SET @pedido_commit := LAST_INSERT_ID();

CALL sp_registrar_item_pedido(@pedido_commit, 1, 2);   -- 2 x R$ 80,00 --
CALL sp_registrar_item_pedido(@pedido_commit, 3, 1);   -- 1 x R$ 40,00 --
CALL sp_pagar_pedido(@pedido_commit, 'PIX');

COMMIT;

SELECT * FROM pedido    WHERE id_pedido = @pedido_commit;   -- total 200,00 / taxa 20,00 / Pago --
SELECT * FROM item_pedido WHERE id_pedido = @pedido_commit;
SELECT * FROM pagamento WHERE id_pedido = @pedido_commit;
SELECT id_lote, nome_lote, qtd_total, qtd_disponivel FROM lote_ingresso WHERE id_lote IN (1, 3);  -- estoque reduzido --

-- TESTE 2 com ROLLBACK: --
-- A compra é desfeita e o estoque volta ao normal --

START TRANSACTION;

INSERT INTO pedido (id_participante) VALUES (12);
SET @pedido_rollback := LAST_INSERT_ID();

CALL sp_registrar_item_pedido(@pedido_rollback, 2, 2);  -- 2 x VIP (R$ 250,00) --

SELECT id_lote, nome_lote, qtd_disponivel AS disponivel_durante_transacao
FROM lote_ingresso WHERE id_lote = 2;

ROLLBACK;

SELECT id_lote, nome_lote, qtd_disponivel AS disponivel_apos_rollback
FROM lote_ingresso WHERE id_lote = 2;                            -- estoque restaurado --

SELECT COUNT(*) AS pedidos_encontrados                  -- pedido desfeito --
FROM pedido WHERE id_pedido = @pedido_rollback;

-- TESTE 3 com SAVEPOINT: --
-- Desfaz apenas parte da transação --

START TRANSACTION;

INSERT INTO pedido (id_participante) VALUES (12);
SET @pedido_sp := LAST_INSERT_ID();

CALL sp_registrar_item_pedido(@pedido_sp, 1, 1);        -- 1 x Pista --
SAVEPOINT sp_apos_item1;

CALL sp_registrar_item_pedido(@pedido_sp, 2, 1);        -- 1 x VIP --
SELECT id_item, id_lote, quantidade, quantidade * preco_unitario AS subtotal
FROM item_pedido WHERE id_pedido = @pedido_sp;          -- 2 itens --

ROLLBACK TO SAVEPOINT sp_apos_item1;                    -- descarta só o item VIP --

SELECT id_item, id_lote, quantidade, quantidade * preco_unitario AS subtotal
FROM item_pedido WHERE id_pedido = @pedido_sp;          -- somente 1 item --

COMMIT;

SELECT id_pedido, status, valor_total, taxa_servico
FROM pedido WHERE id_pedido = @pedido_sp;               -- 80,00 / 8,00 / Pendente --

-- TESTE 4: --
-- Devolve os ingressos ao estoque --

SELECT id_lote, qtd_disponivel AS disponivel_antes_cancelar
FROM lote_ingresso WHERE id_lote = 1;

START TRANSACTION;
CALL sp_cancelar_pedido(@pedido_sp);
COMMIT;

SELECT id_lote, qtd_disponivel AS disponivel_apos_cancelar
FROM lote_ingresso WHERE id_lote = 1;                            -- +1 ingresso --

SELECT id_pedido, status FROM pedido WHERE id_pedido = @pedido_sp;  -- Cancelado --

-- TESTE 5 com Trigger de auditoria de preço: --

START TRANSACTION;
UPDATE lote_ingresso SET preco_unitario = 90.00 WHERE id_lote = 1;
COMMIT;

START TRANSACTION;
UPDATE lote_ingresso SET preco_unitario = 80.00 WHERE id_lote = 1;   -- volta ao valor original --
COMMIT;

-- Alterarando outra coluna não gera log
UPDATE lote_ingresso SET fim_venda = fim_venda WHERE id_lote = 1;

SELECT * FROM log_alteracao_preco ORDER BY id_log;       -- 2 registros --

-- TESTE 6: -- 
-- Validações e erros esperados --

DROP TEMPORARY TABLE IF EXISTS tmp_resultados_testes;
CREATE TEMPORARY TABLE tmp_resultados_testes (
    ordem     INT AUTO_INCREMENT PRIMARY KEY,
    teste     VARCHAR(100),
    resultado VARCHAR(400)
);

DROP PROCEDURE IF EXISTS sp_tmp_testes_validacao;

DELIMITER $$

CREATE PROCEDURE sp_tmp_testes_validacao()
BEGIN
    DECLARE v_msg VARCHAR(400) DEFAULT '';

    -- 6.1 Lote com período de venda encerrado (lote 5)
    BEGIN
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
            INSERT INTO tmp_resultados_testes (teste, resultado)
            VALUES ('6.1 Lote fora do prazo de venda', v_msg);
        END;
        CALL sp_registrar_item_pedido(8, 5, 1);
        INSERT INTO tmp_resultados_testes (teste, resultado)
        VALUES ('6.1 Lote fora do prazo de venda', 'FALHA: deveria ter gerado erro');
    END;

    -- 6.2 Lote esgotado (lote 16 tem 5 ingressos, todos vendidos)
    BEGIN
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
            INSERT INTO tmp_resultados_testes (teste, resultado)
            VALUES ('6.2 Estoque insuficiente (lote esgotado)', v_msg);
        END;
        CALL sp_registrar_item_pedido(8, 16, 1);
        INSERT INTO tmp_resultados_testes (teste, resultado)
        VALUES ('6.2 Estoque insuficiente (lote esgotado)', 'FALHA: deveria ter gerado erro');
    END;

    -- 6.3 Quantidade inválida
    BEGIN
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
            INSERT INTO tmp_resultados_testes (teste, resultado)
            VALUES ('6.3 Quantidade zero', v_msg);
        END;
        CALL sp_registrar_item_pedido(8, 1, 0);
        INSERT INTO tmp_resultados_testes (teste, resultado)
        VALUES ('6.3 Quantidade zero', 'FALHA: deveria ter gerado erro');
    END;

    -- 6.4 Pedido que não está pendente (pedido 1 já está pago)
    BEGIN
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
            INSERT INTO tmp_resultados_testes (teste, resultado)
            VALUES ('6.4 Item em pedido já pago', v_msg);
        END;
        CALL sp_registrar_item_pedido(1, 1, 1);
        INSERT INTO tmp_resultados_testes (teste, resultado)
        VALUES ('6.4 Item em pedido já pago', 'FALHA: deveria ter gerado erro');
    END;

    -- 6.5 Soma dos lotes acima da capacidade do local (local 2: 2000)
    BEGIN
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
            INSERT INTO tmp_resultados_testes (teste, resultado)
            VALUES ('6.5 Capacidade do local excedida', v_msg);
        END;
        UPDATE lote_ingresso SET qtd_total = 5000, qtd_disponivel = 5000 WHERE id_lote = 1;
        INSERT INTO tmp_resultados_testes (teste, resultado)
        VALUES ('6.5 Capacidade do local excedida', 'FALHA: deveria ter gerado erro');
    END;

    -- 6.6 Preço negativo (CHECK chk_lote_preco)
    BEGIN
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
            INSERT INTO tmp_resultados_testes (teste, resultado)
            VALUES ('6.6 Preço negativo', v_msg);
        END;
        UPDATE lote_ingresso SET preco_unitario = -10.00 WHERE id_lote = 1;
        INSERT INTO tmp_resultados_testes (teste, resultado)
        VALUES ('6.6 Preço negativo', 'FALHA: deveria ter gerado erro');
    END;

    -- 6.7 Evento com data de término anterior ao início (CHECK chk_evento_datas)
    BEGIN
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
            INSERT INTO tmp_resultados_testes (teste, resultado)
            VALUES ('6.7 Data fim anterior à data início', v_msg);
        END;
        INSERT INTO evento (id_organizador, id_local, categoria, titulo, data_inicio, data_fim)
        VALUES (1, 1, 'Show', 'Evento inválido', NOW() + INTERVAL 10 DAY, NOW() + INTERVAL 9 DAY);
        INSERT INTO tmp_resultados_testes (teste, resultado)
        VALUES ('6.7 Data fim anterior à data início', 'FALHA: deveria ter gerado erro');
    END;

    -- 6.8 CPF duplicado (UNIQUE uq_participante_cpf)
    BEGIN
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
            INSERT INTO tmp_resultados_testes (teste, resultado)
            VALUES ('6.8 CPF duplicado', v_msg);
        END;
        INSERT INTO participante (nome, cpf, email)
        VALUES ('Participante Duplicado', '32165498701', 'duplicado@email.com');
        INSERT INTO tmp_resultados_testes (teste, resultado)
        VALUES ('6.8 CPF duplicado', 'FALHA: deveria ter gerado erro');
    END;
END$$

DELIMITER ;

CALL sp_tmp_testes_validacao();

SELECT ordem, teste, resultado FROM tmp_resultados_testes ORDER BY ordem;

DROP PROCEDURE IF EXISTS sp_tmp_testes_validacao;
DROP TEMPORARY TABLE IF EXISTS tmp_resultados_testes;

-- TESTE 7 com Functions --

SELECT
    fn_calcular_taxa_servico(150.00)  AS taxa_150,      -- 10% = 15,00 --
    fn_calcular_taxa_servico(200.00)  AS taxa_200,      -- 10% = 20,00 --
    fn_calcular_taxa_servico(200.01)  AS taxa_200_01,   -- 8%  = 16,00 --
    fn_calcular_taxa_servico(1000.00) AS taxa_1000;     -- 8%  = 80,00 --

SELECT id_evento, titulo, fn_lotacao_percentual_evento(id_evento) AS lotacao_percentual
FROM evento
ORDER BY id_evento;

-- Conferindo o estoque x vendas dos lotes de pedidos ativos --

SELECT
    l.id_lote,
    l.nome_lote,
    l.qtd_total,
    l.qtd_disponivel,
    COALESCE(SUM(CASE WHEN p.status NOT IN ('Cancelado','Estornado') THEN ip.quantidade END), 0) AS vendidos_ativos,
    l.qtd_total - l.qtd_disponivel
      - COALESCE(SUM(CASE WHEN p.status NOT IN ('Cancelado','Estornado') THEN ip.quantidade END), 0) AS diferenca
FROM lote_ingresso l
LEFT JOIN item_pedido ip ON ip.id_lote = l.id_lote
LEFT JOIN pedido p       ON p.id_pedido = ip.id_pedido
GROUP BY l.id_lote, l.nome_lote, l.qtd_total, l.qtd_disponivel
ORDER BY l.id_lote;
