DOCKER_COMPOSE := docker compose
SERVICE := dominus-api
EXEC := $(DOCKER_COMPOSE) exec -T $(SERVICE)

.DEFAULT_GOAL := help

.PHONY: help install start up stop down build composer-install jwt-keys migrate fixtures reset shell logs test

help: ## Affiche cette aide
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2}'

install: ## Installation complète de l'environnement de dev (build, up, composer, clés JWT, migrations, fixtures)
	$(DOCKER_COMPOSE) up -d --build --wait
	$(MAKE) composer-install
	$(MAKE) jwt-keys
	$(MAKE) migrate
	$(MAKE) fixtures

start: ## Démarre l'environnement de dev sans écraser les données (up, composer, migrations)
	$(MAKE) up
	$(MAKE) composer-install
	$(MAKE) migrate

up: ## Démarre les conteneurs et attend qu'ils soient prêts
	$(DOCKER_COMPOSE) up -d --wait

stop: ## Arrête les conteneurs
	$(DOCKER_COMPOSE) stop

down: ## Arrête et supprime les conteneurs
	$(DOCKER_COMPOSE) down --remove-orphans

build: ## Construit les images Docker
	$(DOCKER_COMPOSE) build

composer-install: ## Installe les dépendances PHP via Composer
	$(EXEC) composer install --no-interaction --prefer-dist

jwt-keys: ## Génère les clés RSA OAuth2 si elles n'existent pas encore
	$(EXEC) sh -c '\
		mkdir -p config/jwt && \
		if [ ! -f config/jwt/private.key ]; then \
			openssl genrsa -out config/jwt/private.key 2048 && \
			openssl rsa -in config/jwt/private.key -pubout -out config/jwt/public.key && \
			chmod 600 config/jwt/private.key && \
			chmod 644 config/jwt/public.key && \
			echo "Clés OAuth2 générées dans api/config/jwt/"; \
		else \
			echo "Clés OAuth2 déjà présentes dans api/config/jwt/"; \
		fi'

migrate: ## Exécute les migrations Doctrine
	$(EXEC) php bin/console doctrine:migrations:migrate --no-interaction --all-or-nothing

fixtures: ## Charge les fixtures de dev (Foundry - réinitialise la BDD)
	$(EXEC) php bin/console foundry:load-fixtures all dev --no-interaction

reset: migrate fixtures ## Réinitialise la base de données et recharge les fixtures

shell: ## Ouvre un shell dans le conteneur dominus-api
	$(DOCKER_COMPOSE) exec $(SERVICE) sh

logs: ## Suit les logs du conteneur dominus-api
	$(DOCKER_COMPOSE) logs -f $(SERVICE)

test: ## Exécute la suite de tests PHPUnit
	$(EXEC) php bin/phpunit
