.PHONY: help fmt validate plan-network plan-compute plan-alb plan-asg plan-db plan-observability apply apply-network apply-compute apply-alb apply-asg apply-db apply-observability ansible-ping deploy-app verify-health run-failure-tests

SHELL := /bin/bash

help:
	@echo "AWS Production Platform - Infrastructure & Deployment Automation"
	@echo ""
	@echo "Terraform Format & Validate:"
	@echo "  make fmt                  Format all Terraform configurations"
	@echo "  make validate             Validate all Terraform modules"
	@echo ""
	@echo "Terraform Planning:"
	@echo "  make plan-network         Run terraform plan in infrastructure/network"
	@echo "  make plan-compute         Run terraform plan in infrastructure/compute"
	@echo "  make plan-alb             Run terraform plan in infrastructure/alb"
	@echo "  make plan-asg             Run terraform plan in infrastructure/autoscaling"
	@echo "  make plan-db              Run terraform plan in infrastructure/database"
	@echo "  make plan-observability   Run terraform plan in infrastructure/observability"
	@echo ""
	@echo "Terraform Apply (-auto-approve):"
	@echo "  make apply                Apply all infrastructure layers in sequence"
	@echo "  make apply-network        Apply infrastructure/network with -auto-approve"
	@echo "  make apply-compute        Apply infrastructure/compute with -auto-approve"
	@echo "  make apply-alb            Apply infrastructure/alb with -auto-approve"
	@echo "  make apply-asg            Apply infrastructure/autoscaling with -auto-approve"
	@echo "  make apply-db             Apply infrastructure/database with -auto-approve"
	@echo "  make apply-observability  Apply infrastructure/observability with -auto-approve"
	@echo ""
	@echo "Ansible Operations:"
	@echo "  make ansible-ping         Test SSH connectivity to all webservers"
	@echo "  make deploy-app           Execute Ansible playbook across instances"
	@echo ""
	@echo "Validation & Testing Operations:"
	@echo "  make verify-health        Test ALB endpoint and application health"
	@echo "  make run-failure-tests    Execute multi-scenario chaos recovery test suite"

fmt:
	terraform -chdir=infrastructure/network fmt
	terraform -chdir=infrastructure/compute fmt
	terraform -chdir=infrastructure/alb fmt
	terraform -chdir=infrastructure/autoscaling fmt
	terraform -chdir=infrastructure/database fmt
	terraform -chdir=infrastructure/observability fmt

validate:
	terraform -chdir=infrastructure/network validate
	terraform -chdir=infrastructure/compute validate
	terraform -chdir=infrastructure/alb validate
	terraform -chdir=infrastructure/autoscaling validate
	terraform -chdir=infrastructure/database validate
	terraform -chdir=infrastructure/observability validate

# Plan targets
plan-network:
	terraform -chdir=infrastructure/network plan

plan-compute:
	terraform -chdir=infrastructure/compute plan

plan-alb:
	terraform -chdir=infrastructure/alb plan

plan-asg:
	terraform -chdir=infrastructure/autoscaling plan

plan-db:
	terraform -chdir=infrastructure/database plan

plan-observability:
	terraform -chdir=infrastructure/observability plan

# Apply targets (with -auto-approve)
apply-network:
	terraform -chdir=infrastructure/network apply -auto-approve

apply-compute:
	terraform -chdir=infrastructure/compute apply -auto-approve

apply-alb:
	terraform -chdir=infrastructure/alb apply -auto-approve

apply-asg:
	terraform -chdir=infrastructure/autoscaling apply -auto-approve

apply-db:
	terraform -chdir=infrastructure/database apply -auto-approve

apply-observability:
	terraform -chdir=infrastructure/observability apply -auto-approve

apply: apply-network apply-compute apply-alb apply-asg apply-db apply-observability

# Ansible deployment
ansible-ping:
	ansible -i deployment/ansible/inventory.ini webservers -m ping

deploy-app:
	ansible-playbook -i deployment/ansible/inventory.ini deployment/ansible/playbook.yml

# Testing and verification
verify-health:
	@chmod +x scripts/verify-health.sh
	@./scripts/verify-health.sh

run-failure-tests:
	@chmod +x scripts/chaos-recovery-test.sh
	@./scripts/chaos-recovery-test.sh --report
