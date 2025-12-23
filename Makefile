.PHONY: help init plan apply destroy output ssh logs backup status

help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Available targets:'
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}'

init: ## Initialize Terraform
	terraform init

plan: ## Show Terraform execution plan
	terraform plan

apply: ## Apply Terraform configuration
	terraform apply

destroy: ## Destroy Terraform infrastructure
	terraform destroy

output: ## Show Terraform outputs
	terraform output

ssh: ## SSH into the WordPress server
	@SERVER_IP=$$(terraform output -raw server_ip 2>/dev/null); \
	if [ -n "$$SERVER_IP" ]; then \
		echo "Connecting to $$SERVER_IP..."; \
		ssh root@$$SERVER_IP; \
	else \
		echo "Error: Could not get server IP. Has infrastructure been deployed?"; \
		exit 1; \
	fi

logs: ## View installation logs on the server
	@SERVER_IP=$$(terraform output -raw server_ip 2>/dev/null); \
	if [ -n "$$SERVER_IP" ]; then \
		echo "Fetching logs from $$SERVER_IP..."; \
		ssh root@$$SERVER_IP "cat /root/installation-info.txt"; \
	else \
		echo "Error: Could not get server IP. Has infrastructure been deployed?"; \
		exit 1; \
	fi

backup: ## Trigger manual backup on the server
	@SERVER_IP=$$(terraform output -raw server_ip 2>/dev/null); \
	if [ -n "$$SERVER_IP" ]; then \
		echo "Running backup on $$SERVER_IP..."; \
		ssh root@$$SERVER_IP "/root/setup-backup.sh"; \
	else \
		echo "Error: Could not get server IP. Has infrastructure been deployed?"; \
		exit 1; \
	fi

status: ## Check services status on the server
	@SERVER_IP=$$(terraform output -raw server_ip 2>/dev/null); \
	if [ -n "$$SERVER_IP" ]; then \
		echo "Checking services on $$SERVER_IP..."; \
		ssh root@$$SERVER_IP "systemctl status nginx mariadb php8.1-fpm --no-pager"; \
	else \
		echo "Error: Could not get server IP. Has infrastructure been deployed?"; \
		exit 1; \
	fi

validate: ## Validate Terraform configuration
	terraform validate

fmt: ## Format Terraform files
	terraform fmt -recursive

clean: ## Clean Terraform cache and state backups
	rm -rf .terraform/
	rm -f .terraform.lock.hcl
	rm -f terraform.tfstate.backup

check-dns: ## Check DNS configuration
	@echo "Checking DNS for devopsgurus.cloud..."
	@dig +short devopsgurus.cloud A
	@dig +short www.devopsgurus.cloud CNAME

update-wordpress: ## Update WordPress core and plugins
	@SERVER_IP=$$(terraform output -raw server_ip 2>/dev/null); \
	if [ -n "$$SERVER_IP" ]; then \
		echo "Updating WordPress on $$SERVER_IP..."; \
		ssh root@$$SERVER_IP "cd /var/www/wordpress && sudo -u www-data wp core update && sudo -u www-data wp plugin update --all && sudo -u www-data wp theme update --all"; \
	else \
		echo "Error: Could not get server IP. Has infrastructure been deployed?"; \
		exit 1; \
	fi
