CALL sp_registrar_item_pedido(1, 1, 2);
CALL sp_registrar_item_pedido(2, 2, 1);
CALL sp_registrar_item_pedido(3, 3, 2);
CALL sp_registrar_item_pedido(4, 4, 1);
CALL sp_registrar_item_pedido(5, 5, 3);
CALL sp_registrar_item_pedido(6, 6, 2);
CALL sp_registrar_item_pedido(7, 7, 1);
CALL sp_registrar_item_pedido(8, 8, 2);
CALL sp_registrar_item_pedido(9, 9, 1);
CALL sp_registrar_item_pedido(10, 10, 2);

UPDATE pedido
SET status = 'Pago'
WHERE id_pedido IN (1, 2, 3, 4, 5);

INSERT INTO pagamento
(id_pedido, metodo, data_confirmacao, valor_liquidado)
SELECT id_pedido, 'PIX', NOW(), valor_total
FROM pedido
WHERE status = 'Pago';

UPDATE lote_ingresso
SET preco_unitario = 85.00
WHERE id_lote = 1;

SELECT * FROM log_alteracao_preco;

CALL sp_cancelar_pedido(6);

SELECT id_lote, nome_lote, qtd_total, qtd_disponivel
FROM lote_ingresso;

SELECT * FROM vw_resumo_financeiro_eventos;

SELECT * FROM vw_detalhe_ingressos_participante;