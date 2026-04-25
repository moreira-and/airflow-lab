COMPOSE ?= docker compose
SERVICE ?= airflow-apiserver

ifeq ($(OS),Windows_NT)
COPY_ENV = powershell -NoProfile -Command "if (!(Test-Path '.env')) { Copy-Item '.env.example' '.env'; Write-Host 'Created .env' } else { Write-Host '.env already exists' }"
else
COPY_ENV = if [ ! -f .env ]; then cp .env.example .env && echo "Created .env"; else echo ".env already exists"; fi
endif

.PHONY: help setup build start stop restart ps logs config shell init

help:
	@echo Available targets:
	@echo   setup    Copy .env.example to .env when .env does not exist
	@echo   build    Build local Docker Compose images
	@echo   start    Start local services in the background
	@echo   stop     Stop local services
	@echo   restart  Restart local services
	@echo   ps       Show local service status
	@echo   logs     Follow local service logs
	@echo   config   Render and validate Docker Compose configuration
	@echo   shell    Open a shell in SERVICE=name (default: airflow-apiserver)

setup:
	@$(COPY_ENV)

build:
	$(COMPOSE) build

start:
	$(COMPOSE) up -d

stop:
	$(COMPOSE) stop

restart:
	$(COMPOSE) restart

logs:
	$(COMPOSE) logs -f

ps:
	$(COMPOSE) ps

config:
	$(COMPOSE) config

shell:
	$(COMPOSE) exec $(SERVICE) bash

init:
	$(COMPOSE) up airflow-init
