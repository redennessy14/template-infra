PROJECT_NAME ?= tinlake-template

DOCKER_COMPOSE_DEV := docker/compose.dev.yml
DOCKER_COMPOSE_PROD := docker/compose.prod.yml

ENV_DEV := env/infra.dev.env
ENV_PROD := env/infra.prod.env

.PHONY: help
help:
	@echo "Available targets:"
	@echo "  make up-dev        - Запустить dev окружение (docker compose)"
	@echo "  make down-dev      - Остановить dev окружение"
	@echo "  make logs-dev      - Логи всех сервисов dev окружения"
	@echo "  make reset-dev     - Полный ресет dev (down + удаление volumes)"
	@echo "  make up-prod       - Запустить prod-like окружение локально"
	@echo "  make down-prod     - Остановить prod-like окружение"
	@echo "  make k8s-dev-apply - Применить k8s манифесты dev"
	@echo "  make k8s-dev-destroy - Удалить k8s ресурсы dev"
	@echo "  make k8s-prod-apply  - Применить k8s манифесты prod"
	@echo "  make k8s-prod-destroy - Удалить k8s ресурсы prod"

.PHONY: up-dev
up-dev:
	@ENV_FILE=$(ENV_DEV) docker compose --env-file $(ENV_DEV) -f $(DOCKER_COMPOSE_DEV) up -d

.PHONY: down-dev
down-dev:
	@docker compose --env-file $(ENV_DEV) -f $(DOCKER_COMPOSE_DEV) down

.PHONY: logs-dev
logs-dev:
	@docker compose --env-file $(ENV_DEV) -f $(DOCKER_COMPOSE_DEV) logs -f

.PHONY: reset-dev
reset-dev:
	@docker compose --env-file $(ENV_DEV) -f $(DOCKER_COMPOSE_DEV) down -v

.PHONY: up-prod
up-prod:
	@docker compose --env-file $(ENV_PROD) -f $(DOCKER_COMPOSE_PROD) up -d

.PHONY: down-prod
down-prod:
	@docker compose --env-file $(ENV_PROD) -f $(DOCKER_COMPOSE_PROD) down

.PHONY: k8s-dev-apply
k8s-dev-apply:
	@kubectl apply -k k8s/overlays/dev

.PHONY: k8s-dev-destroy
k8s-dev-destroy:
	@kubectl delete -k k8s/overlays/dev --ignore-not-found=true

.PHONY: k8s-prod-apply
k8s-prod-apply:
	@kubectl apply -k k8s/overlays/prod

.PHONY: k8s-prod-destroy
k8s-prod-destroy:
	@kubectl delete -k k8s/overlays/prod --ignore-not-found=true


