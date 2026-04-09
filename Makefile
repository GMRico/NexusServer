# =============================================================================
# NexusForever Docker Makefile
# =============================================================================

COMPOSE := docker compose
SERVICES := auth-server sts-server world-server chat-server group-server character-api

.PHONY: help build up down restart status logs logs-f \
        rebuild shell db-shell create-account migrate extract clean nuke

# ---- Default ----------------------------------------------------------------

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2}'

# ---- Build ------------------------------------------------------------------

build: ## Build all images
	$(COMPOSE) build

rebuild: ## Rebuild a single service (make rebuild s=world-server)
	@[ "$(s)" ] || { echo "Usage: make rebuild s=<service>"; exit 1; }
	$(COMPOSE) build --no-cache $(s)

# ---- Lifecycle --------------------------------------------------------------

up: ## Start the full stack
	$(COMPOSE) up -d

down: ## Stop everything (preserves data)
	$(COMPOSE) down

restart: ## Restart all services (or one: make restart s=world-server)
	$(COMPOSE) restart $(s)

# ---- Observability ----------------------------------------------------------

status: ## Show service status with health
	@$(COMPOSE) ps -a
	@echo ""
	@echo "--- Health Summary ---"
	@for svc in $(SERVICES); do \
		state=$$(docker inspect --format='{{if .State.Health}}{{.State.Health.Status}}{{else}}no-check{{end}}' nexusforever-$${svc}-1 2>/dev/null || echo "not-running"); \
		case $$state in \
			healthy)     color="\033[32m" ;; \
			unhealthy)   color="\033[31m" ;; \
			starting)    color="\033[33m" ;; \
			*)           color="\033[90m" ;; \
		esac; \
		printf "  $$color%-20s %s\033[0m\n" "$$svc" "$$state"; \
	done

logs: ## Tail logs (make logs s=world-server, or all)
	$(COMPOSE) logs --tail 50 $(s)

logs-f: ## Follow logs (make logs-f s=world-server, or all)
	$(COMPOSE) logs -f --tail 50 $(s)

# ---- Dev Helpers ------------------------------------------------------------

shell: ## Open a shell in a running service (make shell s=world-server)
	@[ "$(s)" ] || { echo "Usage: make shell s=<service>"; exit 1; }
	docker exec -it nexusforever-$(s)-1 bash

db-shell: ## Open a MySQL shell
	docker exec -it nexusforever-mysql-1 mysql -u root -p$${MYSQL_ROOT_PASSWORD:-root}

migrate: ## Re-run database migrations
	$(COMPOSE) up db-migrations

create-account: ## Create an account (make create-account u=name p=pass)
	@[ "$(u)" ] && [ "$(p)" ] || { echo "Usage: make create-account u=<username> p=<password>"; exit 1; }
	@echo "Creating account '$(u)'..."
	@docker exec nexusforever-mysql-1 mysql -u root -p$${MYSQL_ROOT_PASSWORD:-root} \
		$${MYSQL_AUTH_DB:-nexus_forever_auth} -e " \
		SELECT id FROM account WHERE email = '$(u)';" 2>/dev/null | grep -q . && \
		{ echo "ERROR: Account '$(u)' already exists."; exit 1; } || true
	@echo "Account must be created via the migration service."
	@echo "Set ACCOUNT_USERNAME=$(u) ACCOUNT_PASSWORD=$(p) and run: make migrate"

extract: ## Extract game data from WildStar client (make extract client=/path/to/Patch)
	@[ "$(client)" ] || { echo "Usage: make extract client=/path/to/WildStar/Patch"; exit 1; }
	./docker/extract-gamedata.sh "$(client)"

# ---- Cleanup ----------------------------------------------------------------

clean: ## Stop everything and remove containers (preserves volumes)
	$(COMPOSE) down --remove-orphans

nuke: ## Stop everything, remove containers AND volumes (full reset)
	@echo "\033[31mThis will destroy all data (databases, queues, world DB).\033[0m"
	@read -p "Type 'yes' to confirm: " confirm && [ "$$confirm" = "yes" ] || { echo "Aborted."; exit 1; }
	$(COMPOSE) down -v --remove-orphans
