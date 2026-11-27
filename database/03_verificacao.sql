-- Executar no SQL Developer / SQLcl depois de criar o schema e inserir dados
SELECT COUNT(*) AS total_leituras FROM leitura;
SELECT COUNT(*) AS total_alertas FROM alerta;
SELECT COUNT(*) AS total_hidrometros FROM hidrometro;
SELECT * FROM vw_consumo_mensal_setor ORDER BY mes,setor;
SELECT * FROM vw_custo_mensal_setor ORDER BY mes,setor;
SELECT * FROM vw_meta_realizado ORDER BY ano_mes,setor;
SELECT * FROM vw_balanco_hidrico ORDER BY mes;
SELECT * FROM vw_alertas_detalhados ORDER BY data_hora DESC;
-- Confira 13 tabelas do modelo e 5 views no schema do projeto
SELECT object_type,COUNT(*) quantidade FROM user_objects WHERE object_type IN ('TABLE','VIEW','TRIGGER') GROUP BY object_type ORDER BY object_type;

SELECT * FROM historico_hidrometro ORDER BY data_evento DESC;
