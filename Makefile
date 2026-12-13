# Atalhos para não decorar comandos longos. Uso: make up-warehouse
up-warehouse:   ## só o Postgres (PR 0, PR 1, PR 2)
	docker compose -f compose.warehouse.yml up -d

up-all:         ## stack inteira, depois que a PR 3 entrar
	docker compose up -d

down:           ## desliga tudo e libera memória (os dados ficam no volume)
	docker compose down

logs:           ## acompanha os logs de todos os serviços
	docker compose logs -f --tail=100


# "-p ar-sp" põe tudo no mesmo projeto do warehouse, então os containers se enxergam pelo nome
up-airflow:     ## só o Airflow, em http://localhost:8080
	docker compose -p ar-sp --env-file .env -f orchestration/compose.airflow.yml up -d --build

up-bi:          ## só o Superset, em http://localhost:8088
	docker compose -p ar-sp --env-file .env -f bi/compose.superset.yml up -d --build

dbt-build:      ## cria e testa todos os modelos do dbt
	cd dbt && uv run --env-file ../.env dbt build

dbt-docs:       ## abre o site com a linhagem em http://localhost:8081
	cd dbt && uv run --env-file ../.env dbt docs generate && uv run --env-file ../.env dbt docs serve --port 8081 --no-browser