# Ar de SP em tempo quase real

Qualidade do ar e clima de 8 cidades do estado de São Paulo, atualizados de hora em hora.

**Fluxo:** Open-Meteo → Airbyte → bronze → dbt → silver e gold → Superset, orquestrado pelo Airflow.

## Como rodar

```bash
cp .env.example .env    # preencha as senhas
make up-warehouse       # sobe o Postgres com schemas e papéis
uv run --env-file .env scripts/load_samples.py   # carrega dados de exemplo
```

## Status

- [x] Warehouse, papéis de acesso e contrato da bronze
- [ ] Ingestão com Airbyte
- [ ] Transformação com dbt
- [ ] Orquestração com Airflow e dashboard no Superset