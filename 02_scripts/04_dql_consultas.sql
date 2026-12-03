-- CONSULTA 1: --
-- Usando INNER JOIN nas tabelas pedidos, participante, item_pedido, lote, evento e organizador --
-- Listando todos os ingressos vendidos em pedidos pagos --

SELECT
    p.id_pedido,
    pa.nome        AS participante,
    e.titulo       AS evento,
    o.nome         AS organizador,
    l.nome_lote    AS lote,
    ip.quantidade,
    ip.preco_unitario,
    ip.quantidade * ip.preco_unitario AS subtotal
FROM pedido p
INNER JOIN participante pa ON pa.id_participante = p.id_participante
INNER JOIN item_pedido ip  ON ip.id_pedido = p.id_pedido
INNER JOIN lote_ingresso l          ON l.id_lote = ip.id_lote
INNER JOIN evento e        ON e.id_evento = l.id_evento
INNER JOIN organizador o   ON o.id_organizador = e.id_organizador
WHERE p.status = 'Pago'
ORDER BY p.id_pedido, e.titulo;

-- CONSULTA 2: --
-- Usando LEFT JOIN para identificar eventos que não tiveram nenhum ingresso vendido --

SELECT
    e.id_evento,
    e.titulo,
    e.status,
    e.data_inicio
FROM evento e
LEFT JOIN lote_ingresso l         ON l.id_evento = e.id_evento
LEFT JOIN item_pedido ip ON ip.id_lote = l.id_lote
GROUP BY e.id_evento, e.titulo, e.status, e.data_inicio
HAVING COUNT(ip.id_item) = 0
ORDER BY e.data_inicio;

-- CONSULTA 2.1: --
-- Usando LEFT JOIN para identificar participantes cadastrados que nunca fizeram um pedido --

SELECT
    pa.id_participante,
    pa.nome,
    pa.email,
    pa.data_cadastro
FROM participante pa
LEFT JOIN pedido p ON p.id_participante = pa.id_participante
WHERE p.id_pedido IS NULL
ORDER BY pa.nome;

-- CONSULTA 3: --
-- Usando Funções de agregação (COUNT, SUM, AVG) com GROUP BY para ver desempenho de vendas por categoria de evento, considerando
-- apenas pedidos pagos número de pedidos, ingressos, receita e ticket médio por item. Usando HAVING para excluir categorias sem vendas --

SELECT
    e.categoria                     AS categoria,
    COUNT(DISTINCT p.id_pedido)     AS qtd_pedidos,
    SUM(ip.quantidade)              AS ingressos_vendidos,
    SUM(ip.quantidade * ip.preco_unitario)                AS receita_bruta,
    ROUND(AVG(ip.preco_unitario), 2) AS preco_medio_ingresso
FROM evento e
INNER JOIN lote_ingresso l         ON l.id_evento = e.id_evento
INNER JOIN item_pedido ip ON ip.id_lote = l.id_lote
INNER JOIN pedido p       ON p.id_pedido = ip.id_pedido
WHERE p.status = 'Pago'
GROUP BY e.categoria
HAVING SUM(ip.quantidade) > 0
ORDER BY receita_bruta DESC;

-- CONSULTA 4: --
-- Usando ORDER BY + filtro de datas + uso de Function para listar eventos agendados para os próximos 60 dias,
-- ordenados do mais próximo ao mais distante --

SELECT
    e.id_evento,
    e.titulo,
    e.data_inicio,
    lo.cidade,
    lo.capacidade_maxima,
    fn_lotacao_percentual_evento(e.id_evento) AS lotacao_percentual
FROM evento e
INNER JOIN local_evento lo ON lo.id_local = e.id_local
WHERE e.status = 'Agendado'
  AND e.data_inicio BETWEEN NOW() AND NOW() + INTERVAL 60 DAY
ORDER BY e.data_inicio ASC;

-- CONSULTA 5: --
-- Usando Agregação + JOIN + Function para ver o ranking dos participantes que mais gastaram (pedidos pagos),
-- com número de pedidos, total gasto, ticket médio por pedido e a taxa de serviço --

SELECT
    pa.id_participante,
    pa.nome                                    AS participante,
    COUNT(p.id_pedido)                         AS qtd_pedidos,
    SUM(p.valor_total)                         AS total_gasto,
    ROUND(AVG(p.valor_total), 2)               AS ticket_medio,
    fn_calcular_taxa_servico(ROUND(AVG(p.valor_total), 2)) AS taxa_sobre_ticket_medio
FROM participante pa
INNER JOIN pedido p ON p.id_participante = pa.id_participante
WHERE p.status = 'Pago'
GROUP BY pa.id_participante, pa.nome
ORDER BY total_gasto DESC;

-- Testando algumas VIEWS --

SELECT * FROM vw_resumo_financeiro_eventos ORDER BY receita_bruta DESC;
SELECT * FROM vw_detalhe_ingressos_participante ORDER BY id_pedido;
