# Imagem do Superset deste projeto: a oficial + o driver do Postgres
FROM apache/superset:6.1.0
USER root
RUN uv pip install --python /app/.venv/bin/python --no-cache psycopg2-binary
USER superset
