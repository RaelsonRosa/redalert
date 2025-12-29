# REDALERT Monitoria (Helm + GitOps + Kind)

Projeto exemplo para monitoramento de Oracle usando:
- Oracle Database Observability Exporter (official)
- Prometheus
- Grafana
- Alertmanager
- Zabbix (in-progress)
- Jmx Exporter (in-progress)
- Helm charts
- GitOps (Flux / ArgoCD) (in-progress)
- GitLab CI (in-progress)
- Kind (local kubernetes)

Estrutura:
- charts/: Helm chart do exporter
- prometheus/: regras e config
- grafana/: dashboards e provisioning
- gitops/: manifests HelmRelease para Flux/ArgoCD
- kind/: configurações e script para criar cluster local

## Como usar (local)

1. Subindo image banco oracle 
   ```bash
   docker compose -f <(cat <<EOF
   version: "3.9"

   services:
   oracle-xe:
      image: gvenzl/oracle-xe:11-full
      container_name: oracle-xe
      ports:
         - "1521:1521"
         - "5500:5500" # opcional
      environment:
         ORACLE_PASSWORD: "admin123"
         ORACLE_DATABASE: "XE"
         APP_USER: "monitor"
         APP_USER_PASSWORD: "monitor123"
      healthcheck:
         test: ["CMD", "bash", "-c", "echo 'select 1 from dual;' | sqlplus -s system/admin123@//localhost:1521/XE"]
         interval: 10s
         timeout: 5s
         retries: 10
   EOF
   ) up -d
   ```
   
2. Testando conexão local
   ```bash
   docker exec -it oracle-xe sqlplus monitor/monitor123@//localhost:1521/XE
   ```
3. Subindo tabelas e rotinas para teste (mock da rotina que vamos monitorar)
   ```bash
   docker exec -i oracle-xe sqlplus monitor/monitor123@//localhost:1521/XE < <(cat <<EOF

   CREATE SEQUENCE rotina_status_seq
      START WITH 1
      INCREMENT BY 1
      NOCACHE
      NOCYCLE;
   /

   CREATE TABLE rotina_status (
      id NUMBER(10) NOT NULL, -- Coluna ID que será preenchida pelo trigger
      rotina VARCHAR2(50),
      status VARCHAR2(20),
      data_execucao DATE DEFAULT SYSDATE,
      -- Define a chave primária
      CONSTRAINT rotina_status_pk PRIMARY KEY (id) 
   );

   CREATE OR REPLACE TRIGGER rotina_status_bir -- BIR = Before Insert Row
   BEFORE INSERT ON rotina_status
   FOR EACH ROW
   BEGIN
      -- Verifica se o ID não foi fornecido (NULL) ou se é 0
      IF :NEW.id IS NULL OR :NEW.id = 0 THEN
         -- Atribui o próximo valor da sequence ao ID da nova linha
         :NEW.id := rotina_status_seq.NEXTVAL;
      END IF;
   END;
   /

   -- Insere os dados (o ID será preenchido automaticamente pelo trigger)
   INSERT INTO rotina_status (rotina, status) VALUES ('rotina_diaria', 'SUCESSO');
   INSERT INTO rotina_status (rotina, status) VALUES ('rotina_diaria', 'ERRO');

   CREATE OR REPLACE PROCEDURE monitor.insere_rotina_status_random AS
   v_status VARCHAR2(20);
      BEGIN
      -- Gera valor aleatório entre 0 e 1
      IF DBMS_RANDOM.VALUE(0, 1) < 0.5 THEN
         v_status := 'SUCESSO';
      ELSE
         v_status := 'ERRO';
      END IF;

      INSERT INTO monitor.rotina_status (rotina, status, data_execucao)
      VALUES ('rotina_diaria', v_status, SYSTIMESTAMP);

      COMMIT;
      END;
      /

      BEGIN
   DBMS_SCHEDULER.CREATE_JOB (
      job_name        => 'JOB_ROTINA_STATUS_RANDOM',
      job_type        => 'STORED_PROCEDURE',
      job_action      => 'MONITOR.INSERE_ROTINA_STATUS_RANDOM',
      start_date      => SYSTIMESTAMP,
      repeat_interval => 'FREQ=MINUTELY;INTERVAL=1',
      enabled         => TRUE,
      comments        => 'Insere status aleatório de rotina a cada 1 minuto'
   );
      END;
      /

   COMMIT;

   GRANT SELECT ON DBA_TABLESPACES TO monitor;
   GRANT SELECT ON DBA_DATA_FILES TO monitor;
   GRANT SELECT ON DBA_FREE_SPACE TO monitor;

   GRANT SELECT_CATALOG_ROLE TO monitor;
   GRANT SELECT ANY DICTIONARY TO monitor;
   GRANT SELECT ON V_$SYSTEM_WAIT_CLASS TO monitor;
   GRANT SELECT ON GV_$SYSTEM_WAIT_CLASS TO monitor;

   GRANT CREATE JOB TO monitor;
   GRANT EXECUTE ON DBMS_SCHEDULER TO monitor;
   GRANT EXECUTE ON DBMS_RANDOM TO monitor;

   EOF
   )
   ```

5. Subir o KIND + cluster Kubernetes
   ```bash
   kind create cluster --config kind/kind-config.yaml
   ```

6. Subir o ingress

   ```bash
   kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml 
   ```

7. Criar namespace

   ```bash
      kubectl create namespace monitoring 
   ```

7. Rodar os projetos

   ```bash 
      helm upgrade --install oracle-exporter charts/oracle-exporter/ -f charts/oracle-exporter/values.yaml -n monitoring  
   ```
   ```bash 
      helm upgrade --install grafana charts/grafana/ -f charts/grafana/values.yaml -n monitoring
   ```
   ```bash 
      helm upgrade --install alertmanager charts/alertmanager/ -f charts/alertmanager/values.yaml -n monitoring
   ```
   ```bash 
      helm upgrade --install prometheus charts/prometheus/ -f charts/prometheus/values.yaml -n monitoring
   ```
   ```bash 
      helm upgrade --install ingress-consolidado charts/ingresss/ -f charts/ingresss/values.yaml -n monitoring
   ```

   ```bash 
      helm upgrade --install zabbix charts/zabbix/ -f charts/zabbix/values.yaml -n monitoring
   ```

   ```bash 
      helm upgrade --install jmx-exporter charts/jmx-exporter/ -f charts/jmx-exporter/values.yaml -n monitoring
   ```

   ```bash 
      helm upgrade --install ingress-consolidado charts/ingresss/ -f charts/ingresss/values.yaml -n monitoring
   ```