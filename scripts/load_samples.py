# /// script
# dependencies = ["psycopg[binary]"]
# ///
# O bloco acima diz ao uv qual biblioteca instalar: psycopg, que conecta o Python ao Postgres.

import json
import os
import uuid
from pathlib import Path

import psycopg

# Qual arquivo de amostra vai para qual tabela da bronze
AMOSTRAS = {
    "bronze.air_quality_hourly": "air_quality_sao_paulo.json",
    "bronze.weather_hourly": "weather_sao_paulo.json",
}
PASTA = Path("contracts/samples")

# Entra no banco como airbyte_writer, porque só ele escreve na bronze
with psycopg.connect(
    host="localhost",
    port=5433,
    dbname="ar_sp",
    user="airbyte_writer",
    password=os.environ["AIRBYTE_WRITER_PASSWORD"],  # vem do .env
) as conexao:
    for tabela, arquivo in AMOSTRAS.items():
        # 1. Cria a tabela com as colunas do contrato, se ela ainda não existir
        conexao.execute(f"""
            create table if not exists {tabela} (
                city text,
                latitude numeric,
                longitude numeric,
                hourly jsonb,
                _airbyte_raw_id text,
                _airbyte_extracted_at timestamptz
            )
        """)

        # 2. Lê o arquivo JSON
        dados = json.loads((PASTA / arquivo).read_text())

        # 3. Insere uma linha. Cada %s é trocado por um valor da lista, na ordem
        conexao.execute(
            f"insert into {tabela} values (%s, %s, %s, %s, %s, now())",
            [
                "sao_paulo",
                dados["latitude"],
                dados["longitude"],
                json.dumps(dados["hourly"]),
                str(uuid.uuid4()),  # um id único, como o Airbyte faria
            ],
        )
        print(f"{tabela}: 1 linha inserida")