.RECIPEPREFIX = >
SHELL := /usr/bin/env bash
override WS := $(shell terraform -chdir=infra workspace show 2>/dev/null || echo dev)
VAR_FILE := envs/$(WS).tfvars

.PHONY: help init plan apply destroy ssh audit backup health drift status

help: ## show this help
> @grep -E '^[a-z-]+:.*## ' Makefile | awk -F':.*## ' '{printf "%-10s %s\n", $$1, $$2}'

init: ## terraform init
> terraform -chdir=infra init

plan: ## terraform plan for current workspace
> terraform -chdir=infra plan -var-file=$(VAR_FILE)

apply: ## terraform apply for current workspace
> terraform -chdir=infra apply -var-file=$(VAR_FILE)

destroy: ## terraform destroy for current workspace
> terraform -chdir=infra destroy -var-file=$(VAR_FILE)

ssh: ## ssh into the bastion
> ssh -F infra/.keys/fleet-$(WS)_ssh_config fleet-bastion

audit: ## hardening audit
> ./scripts/harden-check.sh

backup: ## back up app volumes
> ./scripts/backup.sh

health: ## self-healing health check
> ./scripts/healthcheck.sh

drift: ## drift detection
> ./scripts/drift-check.sh

status: ## fleet status report
> ./scripts/fleet-status.sh
