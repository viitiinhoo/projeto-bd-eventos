SELECT
    e.titulo AS evento,
    o.nome AS organizador,
    le.nome AS local,
    li.nome_lote AS lote,
    li.preco_unitario,
    li.qtd_disponivel
FROM evento e
INNER JOIN organizador o
    ON e.id_organizador = o.id_organizador
INNER JOIN local_evento le
    ON e.id_local = le.id_local
INNER JOIN lote_ingresso li
    ON e.id_evento = li.id_evento
ORDER BY e.titulo;


SELECT
    e.id_evento,
    e.titulo
FROM evento e
LEFT JOIN lote_ingresso li
    ON e.id_evento = li.id_evento
LEFT JOIN item_pedido ip
    ON li.id_lote = ip.id_lote
WHERE ip.id_item IS NULL;


SELECT
    pa.nome AS participante,
    COUNT(DISTINCT p.id_pedido) AS quantidade_pedidos,
    SUM(p.valor_total) AS valor_total_pedido,
    AVG(p.valor_total) AS valor_medio_pedido
FROM participante pa
LEFT JOIN pedido p
    ON pa.id_participante = p.id_participante
GROUP BY pa.id_participante, pa.nome
ORDER BY valor_total_pedido DESC;


SELECT
    e.titulo,
    e.data_inicio,
    e.status,
    fn_lotacao_percentual_evento(e.id_evento)
        AS percentual_lotacao
FROM evento e
WHERE e.data_inicio >= NOW()
ORDER BY e.data_inicio ASC;


SELECT
    e.categoria,
    e.titulo AS evento,
    COUNT(ip.id_item) AS quantidade_itens,
    SUM(ip.quantidade) AS ingressos_comprados,
    SUM(ip.quantidade * ip.preco_unitario) AS receita_bruta
FROM evento e
INNER JOIN lote_ingresso li
    ON e.id_evento = li.id_evento
INNER JOIN item_pedido ip
    ON li.id_lote = ip.id_lote
INNER JOIN pedido p
    ON ip.id_pedido = p.id_pedido
WHERE p.status = 'Pago'
GROUP BY e.categoria, e.id_evento, e.titulo
ORDER BY receita_bruta DESC;
