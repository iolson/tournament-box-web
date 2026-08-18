# Convenience wrappers around docker compose. Everything here is optional —
# you can always use `docker compose ...` directly.

.PHONY: help setup up down restart logs logs-api ps pull update backup

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2}'

setup: ## Interactive first-time setup (generates .env, starts everything)
	./setup.sh

up: ## Start the stack in the background
	docker compose up -d

down: ## Stop the stack (keeps data)
	docker compose down

restart: ## Restart all services
	docker compose restart

logs: ## Follow logs from all services
	docker compose logs -f

logs-api: ## Follow just the G5API backend logs
	docker compose logs -f g5api

ps: ## Show service status
	docker compose ps

pull: ## Pull the latest images
	docker compose pull

update: ## Pull latest images and recreate containers
	docker compose pull && docker compose up -d

backup: ## Dump the database to backups/get5-<timestamp>.sql
	@mkdir -p backups
	docker compose exec -T db sh -c 'exec mariadb-dump -uget5 -p"$$MARIADB_PASSWORD" get5' \
		> backups/get5-$(shell date +%Y%m%d%H%M%S).sql
	@echo "Wrote backups/get5-*.sql"
