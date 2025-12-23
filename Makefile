.PHONY: help init plan apply destroy output ssh logs backup status

# Helper function to get server IP from Terraform output
GET_SERVER_IP = $(shell terraform output -raw server_ip 2>/dev/null)

# Helper function to check if server IP is available
define check-server-ip
	@if [ -z "$(GET_SERVER_IP)" ]; then \
		echo "Error: Could not get server IP. Has infrastructure been deployed?"; \
		exit 1; \
	fi
endef

# Helper function to execute commands on the server
# Usage: $(call run-on-server,description,command)
define run-on-server
	$(check-server-ip)
	@SERVER_IP="$(GET_SERVER_IP)"; \
	echo "$(1) $$SERVER_IP..."; \
	ssh root@$$SERVER_IP "$(2)"
endef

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
	$(check-server-ip)
	@echo "Connecting to $(GET_SERVER_IP)..."
	@ssh root@$(GET_SERVER_IP)

logs: ## View installation logs on the server
	$(call run-on-server,Fetching logs from,cat /root/installation-info.txt)

backup: ## Trigger manual backup on the server
	$(call run-on-server,Running backup on,/root/setup-backup.sh)

status: ## Check services status on the server
	$(call run-on-server,Checking services on,systemctl status nginx mariadb php8.1-fpm --no-pager)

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
	$(call run-on-server,Updating WordPress on,cd /var/www/wordpress && sudo -u www-data wp core update && sudo -u www-data wp plugin update --all && sudo -u www-data wp theme update --all)
