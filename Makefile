COMPOSE ?= docker compose
DEV_FILE := deploy/docker-compose.dev.yml
PROD_FILE := deploy/docker-compose.yml

.PHONY: help dev-up dev-down dev-logs prod-up prod-down prod-logs seed test test-backend test-web backup

help:
	@echo "Kumi commands:"
	@echo "  make dev-up     Start MariaDB + API + Laravel web with hot reload (API :8000, web :8080)"
	@echo "  make dev-down   Stop the development stack"
	@echo "  make dev-logs   Follow API and web logs"
	@echo "  make prod-up    Start DB + API + Laravel web + Caddy (HTTPS)"
	@echo "  make prod-down  Stop the production stack"
	@echo "  make prod-logs  Follow production logs"
	@echo "  make seed       Run the idempotent seed inside the API container"
	@echo "  make test       Run backend, Laravel, and Flutter tests"
	@echo "  make backup     Dump MariaDB to deploy/backup.sql"

dev-up:
	$(COMPOSE) -f $(DEV_FILE) up -d --build

dev-down:
	$(COMPOSE) -f $(DEV_FILE) down

dev-logs:
	$(COMPOSE) -f $(DEV_FILE) logs -f api web

prod-up:
	$(COMPOSE) -f $(PROD_FILE) up -d --build

prod-down:
	$(COMPOSE) -f $(PROD_FILE) down

prod-logs:
	$(COMPOSE) -f $(PROD_FILE) logs -f api web caddy

seed:
	$(COMPOSE) -f $(DEV_FILE) exec api python -m app.seed

test: test-backend test-web
	flutter test

test-backend:
	cd backend && .venv/bin/python -m pytest -q

test-web:
	cd webapp && php artisan test

backup:
	cd deploy && $(COMPOSE) -f docker-compose.yml exec -T db \
		sh -c 'mariadb-dump -u root -p"$$MARIADB_ROOT_PASSWORD" "$$MARIADB_DATABASE"' > backup.sql
