.PHONY: help fmt validate test-network test-alb test-asg ansible-ping deploy-app verify-health

SHELL := /bin/bash

help:
	@echo "AWS Production Platform - Infrastructure & Deployment Automation"
	@echo ""
	@echo "Terraform Operations:"
	@echo "  make fmt               Format all Terraform configurations"
	@echo "  make validate          Validate all Terraform modules"
	@echo "  make plan-network      Run terraform plan in infrastructure/network"
	@echo "  make plan-alb          Run terraform plan in infrastructure/alb"
	@echo "  make plan-asg          Run terraform plan in infrastructure/autoscaling"
	@echo ""
	@echo "Ansible Operations:"
	@echo "  make ansible-ping      Test SSH connectivity to all webservers"
	@echo "  make deploy-app        Execute Ansible playbook across instances"
	@echo ""
	@echo "Validation Operations:"
	@echo "  make verify-health     Test ALB endpoint and application health"

fmt:
	terraform -chdir=infrastructure/network fmt
	terraform -chdir=infrastructure/compute fmt
	terraform -chdir=infrastructure/alb fmt
	terraform -chdir=infrastructure/autoscaling fmt

validate:
	terraform -chdir=infrastructure/network validate
	terraform -chdir=infrastructure/compute validate
	terraform -chdir=infrastructure/alb validate
	terraform -chdir=infrastructure/autoscaling validate

plan-network:
	terraform -chdir=infrastructure/network plan

plan-alb:
	terraform -chdir=infrastructure/alb plan

plan-asg:
	terraform -chdir=infrastructure/autoscaling plan

ansible-ping:
	ansible -i deployment/ansible/inventory.ini webservers -m ping

deploy-app:
	ansible-playbook -i deployment/ansible/inventory.ini deployment/ansible/playbook.yml

verify-health:
	@chmod +x scripts/verify-health.sh
	@./scripts/verify-health.sh
