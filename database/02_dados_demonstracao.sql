-- DADOS FICTICIOS. Executar apenas UMA vez, depois do 01_schema_oracle.sql.
INSERT INTO empresa(razao_social,cnpj,segmento) VALUES ('Industria HidroSmart Demonstracao','12345678000199','Industrial');
INSERT INTO unidade(id_empresa,nome,tipo_unidade,cidade,uf,cep) VALUES (1,'Fabrica Principal','INDUSTRIAL','Sao Paulo','SP','03000000');
INSERT INTO tipo_rede(nome,potavel,descricao) VALUES ('Potavel','S','Agua potavel');
INSERT INTO tipo_rede(nome,potavel,descricao) VALUES ('Reuso','N','Agua de reuso');
INSERT INTO setor(id_unidade,nome) VALUES (1,'Laboratorio de Qualidade');
INSERT INTO setor(id_unidade,nome) VALUES (1,'Lavanderia');
INSERT INTO setor(id_unidade,nome) VALUES (1,'Caldeira');
INSERT INTO setor(id_unidade,nome) VALUES (1,'Torres de Resfriamento');
INSERT INTO setor(id_unidade,nome) VALUES (1,'Vestiarios');
INSERT INTO setor(id_unidade,nome) VALUES (1,'Banheiros');
INSERT INTO setor(id_unidade,nome) VALUES (1,'Entrada Geral');
INSERT INTO hidrometro(id_setor,id_tipo_rede,codigo,numero_serie,tipo_medicao,status) VALUES (1,1,'H012','HS-012','SETORIAL','ATIVO');
INSERT INTO hidrometro(id_setor,id_tipo_rede,codigo,numero_serie,tipo_medicao,status) VALUES (2,1,'H020','HS-020','SETORIAL','ATIVO');
INSERT INTO hidrometro(id_setor,id_tipo_rede,codigo,numero_serie,tipo_medicao,status) VALUES (3,1,'H021','HS-021','SETORIAL','ATIVO');
INSERT INTO hidrometro(id_setor,id_tipo_rede,codigo,numero_serie,tipo_medicao,status) VALUES (4,1,'H022','HS-022','SETORIAL','ATIVO');
INSERT INTO hidrometro(id_setor,id_tipo_rede,codigo,numero_serie,tipo_medicao,status) VALUES (5,1,'H023','HS-023','SETORIAL','ATIVO');
INSERT INTO hidrometro(id_setor,id_tipo_rede,codigo,numero_serie,tipo_medicao,status) VALUES (6,1,'H024','HS-024','SETORIAL','ATIVO');
INSERT INTO hidrometro(id_setor,id_tipo_rede,codigo,numero_serie,tipo_medicao,status) VALUES (7,1,'H001','HS-001','GERAL','ATIVO');
INSERT INTO tarifa(id_unidade,valor_m3,data_inicio) VALUES (1,12,DATE '2026-01-01');
INSERT INTO tipo_alerta(codigo,descricao,percentual_limite,leituras_consecutivas,severidade) VALUES ('CONSUMO_ALTO','Consumo acima do padrao',30,5,'ALTA');
INSERT INTO tipo_alerta(codigo,descricao,percentual_limite,leituras_consecutivas,severidade) VALUES ('META_EXCEDIDA','Meta mensal excedida',20,1,'MEDIA');
INSERT INTO tipo_alerta(codigo,descricao,percentual_limite,leituras_consecutivas,severidade) VALUES ('PERDA_REDE','Possivel perda na rede',4,1,'ALTA');
INSERT INTO perfil(nome,descricao) VALUES ('ADMIN','Administrador');
-- Geracao de leituras diarias demonstrativas (7 medidores, jan-out 2026)
DECLARE
 TYPE nums IS TABLE OF NUMBER INDEX BY PLS_INTEGER;
 v_base nums; v_day DATE; v_total NUMBER; v_geral NUMBER;
BEGIN
 v_base(1):=460; v_base(2):=1150; v_base(3):=820; v_base(4):=670; v_base(5):=235; v_base(6):=315;
 FOR i IN 0..303 LOOP
  v_day:=DATE '2026-01-01'+i; v_geral:=0;
  FOR j IN 1..6 LOOP
   v_total:=v_base(j)/EXTRACT(DAY FROM LAST_DAY(v_day));
   IF j=1 AND v_day>=DATE '2026-10-25' THEN v_total:=v_total*1.38; END IF;
   IF j=2 AND v_day<DATE '2026-06-01' THEN v_total:=v_total*1.17; END IF;
   IF j=3 AND v_day>=DATE '2026-10-01' THEN v_total:=v_total*1.20; END IF;
   INSERT INTO leitura(id_hidrometro,data_hora,consumo_m3) VALUES (j,CAST(v_day AS TIMESTAMP)+INTERVAL '12' HOUR,ROUND(v_total,3));
   v_geral:=v_geral+v_total;
  END LOOP;
  INSERT INTO leitura(id_hidrometro,data_hora,consumo_m3) VALUES (7,CAST(v_day AS TIMESTAMP)+INTERVAL '12' HOUR,ROUND(v_geral*1.035,3));
 END LOOP;
END;
/
INSERT INTO alerta(id_hidrometro,id_tipo_alerta,data_hora,valor_identificado,media_referencia,status,observacao) VALUES (1,1,TIMESTAMP '2026-10-28 14:30:00',22.4,16.2,'ATIVO','Cenario simulado, nao gerado automaticamente');
INSERT INTO alerta(id_hidrometro,id_tipo_alerta,data_hora,valor_identificado,media_referencia,status) VALUES (3,2,TIMESTAMP '2026-10-30 12:00:00',980,800,'ATIVO');
INSERT INTO alerta(id_hidrometro,id_tipo_alerta,data_hora,valor_identificado,media_referencia,status) VALUES (4,2,TIMESTAMP '2026-10-30 12:00:00',735,600,'ATIVO');
INSERT INTO alerta(id_hidrometro,id_tipo_alerta,data_hora,valor_identificado,media_referencia,status) VALUES (2,1,TIMESTAMP '2026-05-15 12:00:00',1350,1150,'RESOLVIDO');
INSERT INTO alerta(id_hidrometro,id_tipo_alerta,data_hora,valor_identificado,media_referencia,status) VALUES (7,3,TIMESTAMP '2026-09-15 12:00:00',4.94,3.38,'RESOLVIDO');
INSERT INTO meta_consumo(id_setor,ano_mes,volume_meta_m3) VALUES (1,DATE '2026-10-01',500);
INSERT INTO meta_consumo(id_setor,ano_mes,volume_meta_m3) VALUES (2,DATE '2026-10-01',1200);
INSERT INTO meta_consumo(id_setor,ano_mes,volume_meta_m3) VALUES (3,DATE '2026-10-01',800);
INSERT INTO meta_consumo(id_setor,ano_mes,volume_meta_m3) VALUES (4,DATE '2026-10-01',600);
COMMIT;

-- Historico ficticio, referencia 31/10/2026.
UPDATE hidrometro SET data_instalacao=DATE '2022-01-10';
INSERT INTO historico_hidrometro(id_hidrometro,tipo,data_evento,observacao) SELECT id_hidrometro,'INSTALACAO',TIMESTAMP '2022-01-10 09:00:00','Instalacao original' FROM hidrometro;
INSERT INTO historico_hidrometro(id_hidrometro,tipo,data_evento,duracao_min,observacao) SELECT id_hidrometro,'SUBSTITUICAO',TIMESTAMP '2024-03-15 09:00:00',60,'Troca programada' FROM hidrometro;
INSERT INTO historico_hidrometro(id_hidrometro,tipo,data_evento,duracao_min,proxima_manutencao,observacao) SELECT id_hidrometro,'MANUTENCAO',TIMESTAMP '2026-05-04 09:00:00',45,CASE WHEN codigo='H020' THEN DATE '2026-11-04' ELSE DATE '2026-12-04' END,'Inspecao preventiva' FROM hidrometro;
INSERT INTO historico_hidrometro(id_hidrometro,tipo,data_evento,duracao_min,observacao) SELECT id_hidrometro,'CALIBRACAO',TIMESTAMP '2026-05-04 10:00:00',60,'Verificacao de precisao' FROM hidrometro;
INSERT INTO historico_hidrometro(id_hidrometro,tipo,data_evento,observacao) SELECT id_hidrometro,'FALHA_COMUNICACAO',TIMESTAMP '2026-10-31 12:05:00','Falha simulada de transmissao; cobertura de dados pode estar incompleta' FROM hidrometro WHERE codigo='H024';
INSERT INTO historico_hidrometro(id_hidrometro,tipo,data_evento,duracao_min,observacao) SELECT id_hidrometro,'SUBSTITUICAO',TIMESTAMP '2026-10-30 09:00:00',60,'Equipamento substituido; medicao normalizada' FROM hidrometro WHERE codigo='H023';
COMMIT;
