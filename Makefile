# Atalhos para não decorar comandos longos. Uso: make up-warehouse
up-warehouse:   ## só o Postgres (PR 0, PR 1, PR 2)
	docker compose -f compose.warehouse.yml up -d

up-all:         ## stack inteira, depois que a PR 3 entrar
	docker compose up -d

down:           ## desliga tudo e libera memória (os dados ficam no volume)
	docker compose down

logs:           ## acompanha os logs de todos os serviços
	docker compose logs -f --tail=100

dbt-build:      ## cria e testa todos os modelos do dbt
	cd dbt && uv run --env-file ../.env dbt build

dbt-docs:       ## abre o site com a linhagem em http://localhost:8081
	cd dbt && uv run --env-file ../.env dbt docs generate && uv run --env-file ../.env dbt docs serve --port 8081 --no-browser
