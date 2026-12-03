# Plataforma de Gestão de Eventos e Ingressos

Projeto Prático Final da disciplina **Sistemas de Banco de Dados** (Prof. Felipe Camargo).
Banco de dados relacional de uma plataforma de gestão de eventos e venda de ingressos, semelhante ao Sympla.

## Integrantes do Grupo
* Kauã da Silva Mota  (RGM: 11261105062)
* Pedro Davi de Carvalho Faria (RGM: 11262502059)
* Vicktor Barberá Nogueira (RGM: 11261505459)
* Victor Eduardo do Nascimento Gomes de Oliveira (RGM: 11261506357)

## Ambiente Utilizado
* SGBD: MySQL 8.0
* Ferramenta: MySQL Workbench
* Modelagem: Draw.io

## Estrutura do Projeto
```
projeto-bd-eventos/
├── README.md
├── 01_modelagem/
│   ├── 01_mer_descricao.pdf     -> MER descritivo (entidades, atributos, PKs, compostos/derivados, relacionamentos e cardinalidades)
│   │
│   ├── 02_der_conceitual.png    -> DER conceitual (notação de Chen)
│   │
│   ├── 03_modelo_logico.png     -> Modelo Lógico (tabelas, colunas, PK, FK e cardinalidades)
│   │
│   └── 04_modelo_fisico.png     -> Modelo Físico (tipos, NOT NULL, DEFAULT, UNIQUE, CHECK, índices e objetos programáveis)
│
├── 02_scripts/
│   ├── 01_ddl_estrutura.sql
│   ├── 02_dml_carga.sql
│   ├── 03_objetos_prog.sql
│   ├── 04_dql_consultas.sql
│   └── 05_dtl_testes.sql
└── 03_evidencias/
    └── Explicacao_Projeto_M2.pdf   -> explicação escrita de cada parte do código (substitui o vídeo, conforme alteração do professor)
```

## Ordem de Execução dos Scripts
1. Executar `01_ddl_estrutura.sql` para criar o schema `plataforma_eventos` e as tabelas.
2. Executar `02_dml_carga.sql` para popular os dados iniciais.
3. Executar `03_objetos_prog.sql` para compilar Views, Functions, Procedures e Triggers.
4. Executar `04_dql_consultas.sql` para visualizar os relatórios analíticos.
5. Executar `05_dtl_testes.sql` para testar as transações, procedures e triggers.

Antes dos scripts 02 a 05, o banco deve estar selecionado (`USE plataforma_eventos;`).

## Modelagem
* **Entidades:** organizador, local_evento, evento, lote_ingresso, participante, pedido, item_pedido (entidade associativa), pagamento e log_alteracao_preco.
* **Relacionamentos:**

| Relacionamento | Entidades | Cardinalidade |
|---|---|---|
| CADASTRA | ORGANIZADOR - EVENTO | 1:N |
| SEDIA | LOCAL_EVENTO - EVENTO | 1:N |
| POSSUI | EVENTO - LOTE_INGRESSO | 1:N |
| REALIZA | PARTICIPANTE - PEDIDO | 1:N |
| CONTÉM (ITEM_PEDIDO) | PEDIDO - LOTE_INGRESSO | N:N |
| GERA | PEDIDO - PAGAMENTO | 1:1 |
| REGISTRA | LOTE_INGRESSO - LOG_ALTERACAO_PRECO | 1:N |

* **Normalização:** o modelo está na 3FN. O relacionamento N:N entre pedido e lote_ingresso foi resolvido pela tabela associativa `item_pedido`, e o endereço do local foi dividido em colunas atômicas (endereco, numero, bairro, cidade, estado, cep).

## Objetos Programáveis (03_objetos_prog.sql)
* **Views:** `vw_resumo_financeiro_eventos` (ingressos vendidos, receita bruta e líquida por evento, só pedidos pagos) e `vw_detalhe_ingressos_participante` (o que cada participante comprou).
* **Functions:** `fn_calcular_taxa_servico` (10% até R$ 200,00 e 8% acima) e `fn_lotacao_percentual_evento` (percentual de ocupação do local, contando pedidos pendentes e pagos).
* **Procedures:** `sp_registrar_item_pedido` (valida pedido, lote, status do evento, prazo de venda e estoque com `SIGNAL SQLSTATE`, e recalcula total e taxa do pedido), `sp_pagar_pedido` (confirma o pagamento de um pedido pendente) e `sp_cancelar_pedido` (cancela o pedido e devolve o estoque).
* **Triggers:** `trg_atualizar_estoque_apos_venda` (baixa o estoque a cada item vendido), `trg_auditoria_preco_lote` (registra alterações de preço), `trg_valida_capacidade_lote_ins` e `trg_valida_capacidade_lote_upd` (impedem que a soma dos lotes ultrapasse a capacidade do local).

## Justificativa dos Índices Criados
* `idx_evento_data_status`: criado nas colunas `(data_inicio, status)` da tabela `evento` para acelerar a busca de eventos por data e status, como a consulta 4 (eventos agendados nos próximos 60 dias).
* `idx_lote_evento_periodo`: criado nas colunas `(id_evento, inicio_venda, fim_venda)` da tabela `lote_ingresso` para agilizar a listagem dos lotes de um evento e o seu período de venda, usados nas triggers de capacidade, na função de lotação e nas views.
* `idx_pedido_participante_status`: criado nas colunas `(id_participante, status)` da tabela `pedido` para otimizar o histórico de compras do participante filtrado por status, como na consulta 5 (ranking de pedidos pagos) e na consulta 2.1.
* `idx_item_lote_pedido`: criado nas colunas `(id_lote, id_pedido)` da tabela `item_pedido` para acelerar o cálculo de ingressos vendidos por lote e a ligação com o pedido, usados nas views financeiras, na função de lotação e nas consultas 2 e 3.

## Documentação (substitui o vídeo de demonstração)
Por orientação do professor, o vídeo foi substituído pelo documento `03_evidencias/Explicacao_Projeto_M2.pdf`, que explica o DER, o Modelo Lógico, o Modelo Físico e cada parte dos scripts SQL (DDL, DML, objetos programáveis, consultas e testes).
