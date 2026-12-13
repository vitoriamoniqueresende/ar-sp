# Imagem do Airflow deste projeto: a oficial + o operador do Airbyte + o dbt
FROM apache/airflow:3.4.1-python3.12

# Operador que dispara o sync do Airbyte. A versão do Airflow vai junto para o pip não trocá-la.
RUN pip install --no-cache-dir "apache-airflow==3.4.1" "apache-airflow-providers-airbyte==6.2.0"

# O dbt fica num ambiente separado, para as bibliotecas dele não brigarem com as do Airflow
RUN python -m venv /opt/airflow/dbt_venv \
 && /opt/airflow/dbt_venv/bin/pip install --no-cache-dir "dbt-core==1.11.*" "dbt-postgres==1.11.*"

# Pasta do histórico do Airflow (vira um volume no compose)
RUN mkdir -p /opt/airflow/data
