import os
from datetime import datetime

from airflow.sdk import DAG
from airflow.providers.airbyte.operators.airbyte import AirbyteTriggerSyncOperator
from airflow.providers.standard.operators.bash import BashOperator

with DAG(
    dag_id="ar_sp_horario",
    schedule="@hourly",              # de hora em hora, com @ na frente
    start_date=datetime(2026, 12, 1),
    catchup=False,               # não recupera as horas passadas
) as dag:

    # Passo 1: pede ao Airbyte para sincronizar (Open-Meteo -> bronze)
    ingestao = AirbyteTriggerSyncOperator(
        task_id="airbyte_sync",
        airbyte_conn_id="airbyte_default",
        connection_id=os.environ["AIRBYTE_CONN_OPEN_METEO"],
    )

    # Passo 2: roda silver, gold e testes do dbt
    transformacao = BashOperator(
        task_id="dbt_build",
        bash_command=(
            "/opt/airflow/dbt_venv/bin/dbt build "
            "--project-dir /opt/airflow/dbt --profiles-dir /opt/airflow/dbt "
            "--target prod"
        ),
    )

    ingestao >> transformacao                   # primeiro a ingestão, depois a transformação