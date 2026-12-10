# Atalhos para não decorar comandos longos. Uso: make up-warehouse
up-warehouse:   ## só o Postgres (PR 0, PR 1, PR 2)
	docker compose -f compose.warehouse.yml up -d

up-all:         ## stack inteira, depois que a PR 3 entrar
	docker compose up -d

down:           ## desliga tudo e libera memória (os dados ficam no volume)
	docker compose down

logs:           ## acompanha os logs de todos os serviços
	docker compose logs -f --tail=100
