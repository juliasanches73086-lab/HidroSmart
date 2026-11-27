-- Execute apenas este arquivo no banco existente. Preserva os registros.
-- Detecta cinco leituras consecutivas acima da media das 30 anteriores.
CREATE OR REPLACE TRIGGER trg_alerta_automatico
FOR INSERT ON leitura
COMPOUND TRIGGER
  TYPE ids_t IS TABLE OF NUMBER INDEX BY PLS_INTEGER;
  ids ids_t;
  AFTER EACH ROW IS
  BEGIN ids(ids.COUNT+1):=:NEW.id_hidrometro; END AFTER EACH ROW;
  AFTER STATEMENT IS
    v_h NUMBER; v_id NUMBER; v_lim NUMBER; v_n NUMBER; v_media NUMBER; v_min NUMBER;
    v_count NUMBER; v_base NUMBER; v_val NUMBER; v_data TIMESTAMP; v_tipo VARCHAR2(10);
  BEGIN
    SELECT id_tipo_alerta,percentual_limite,leituras_consecutivas INTO v_id,v_lim,v_n FROM tipo_alerta WHERE codigo='CONSUMO_ALTO';
    FOR i IN 1..ids.COUNT LOOP
      v_h:=ids(i);
      SELECT tipo_medicao INTO v_tipo FROM hidrometro WHERE id_hidrometro=v_h;
      IF v_tipo='SETORIAL' THEN
        SELECT AVG(CASE WHEN rn>v_n THEN consumo_m3 END),MIN(CASE WHEN rn<=v_n THEN consumo_m3 END),COUNT(CASE WHEN rn<=v_n THEN 1 END),COUNT(CASE WHEN rn>v_n THEN 1 END),MAX(CASE WHEN rn=1 THEN consumo_m3 END),MAX(data_hora)
        INTO v_media,v_min,v_count,v_base,v_val,v_data
        FROM (SELECT consumo_m3,data_hora,ROW_NUMBER() OVER(ORDER BY data_hora DESC) rn FROM leitura WHERE id_hidrometro=v_h) WHERE rn<=v_n+30;
        IF v_count=v_n AND v_base>=7 AND v_media>0 AND v_min>v_media*(1+v_lim/100) THEN
          INSERT INTO alerta(id_hidrometro,id_tipo_alerta,data_hora,valor_identificado,media_referencia,observacao)
          SELECT v_h,v_id,v_data,v_val,v_media,'Consumo elevado em leituras consecutivas.' FROM dual
          WHERE NOT EXISTS (SELECT 1 FROM alerta WHERE id_hidrometro=v_h AND id_tipo_alerta=v_id AND (status='ATIVO' OR data_hora=v_data));
        END IF;
      END IF;
    END LOOP;
  EXCEPTION WHEN NO_DATA_FOUND THEN NULL;
  END AFTER STATEMENT;
END;
/
SHOW ERRORS TRIGGER trg_alerta_automatico;
UPDATE alerta SET observacao='Consumo acima do padrão registrado.' WHERE observacao='Cenario simulado, nao gerado automaticamente';
UPDATE historico_hidrometro SET observacao='Falha de transmissão; cobertura de dados pode estar incompleta' WHERE observacao LIKE 'Falha simulada%';
COMMIT;
