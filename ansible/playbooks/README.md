# Ansible Playbooks for AWX

This directory contains Ansible playbooks designed for execution through AWX (Ansible Tower/AWX) to automate infrastructure management tasks. All playbooks are idempotent and can be safely re-run.

## 📁 Playbook Categories

### **configuration-management/**
Contains playbooks that deploy and manage Docker-based infrastructure services.

- **`deploy-traefik.yml`** - Deploys Traefik reverse proxy with Let's Encrypt certificates
  - Copies Docker Compose files, static/dynamic configs, and environment variables
  - Creates necessary directories (`/opt/services/traefik`, `/opt/services/traefik/letsencrypt`)
  - Restarts Traefik containers with updated configuration

- **`deploy-monitoring-stack.yml`** - Deploys Prometheus, Grafana, and monitoring components
  - Sets up complete monitoring infrastructure
  - Configures Prometheus scraping targets and Grafana dashboards

- **`deploy-qbittorrent.yml`** - Deploys qBittorrent with WireGuard VPN
  - Includes VPN configuration for secure torrenting
  - Sets up network isolation and port forwarding

- **`deploy-cloudflare-ddns.yml`** - Deploys Cloudflare DDNS updater
  - Updates DNS records dynamically using Cloudflare API
  - Runs as a scheduled Docker container

- **`node-exporter.yml`** - Deploys Prometheus Node Exporter
  - Exposes system metrics for Prometheus scraping
  - Required for monitoring stack functionality

### **connection-check/**
Network connectivity and validation playbooks.

- **`ping.yml`** - Basic connectivity test using Ansible ping module
  - Verifies SSH connectivity and Ansible reachability
  - Useful for testing inventory configurations

- **`ping_openwrt.yml`** - Specialized connectivity test for OpenWRT devices
  - Tests network connectivity to OpenWRT routers
  - Validates routing and firewall configurations

### **update-management/**
System maintenance and update automation playbooks.

- **`update_ubuntu.yml`** - Complete Ubuntu system update
  - Updates apt cache, upgrades all packages, removes unnecessary packages
  - Includes system reboot if kernel updates require it

- **`update_centos.yml`** - CentOS/RHEL system updates
  - Uses yum/dnf for package management
  - Handles different CentOS versions appropriately

- **`update_openwrt.yml`** - OpenWRT firmware and package updates
  - Updates OpenWRT packages via opkg
  - Handles router-specific update procedures

- **`update_docker_deployments.yml`** - Updates all deployed Docker stacks
  - Pulls latest container images for all services
  - Recreates containers with updated images
  - Targets: Traefik, monitoring-stack, qbittorrent, cloudflare-ddns

## 🚀 Usage in AWX

### Setup Requirements
- **Project**: Create an AWX project pointing to this repository
- **Inventory**: Define target hosts (managed in AWX, not in this repo)
- **Credentials**: SSH credentials for connecting to managed nodes
- **Extra Variables**: Optional environment-specific variables

### Running Playbooks
1. Create Job Templates for each playbook
2. Assign inventory, credentials, and variables
3. Execute manually or schedule recurring runs
4. Monitor execution logs and handle any failures

### Best Practices
- **Test in staging first** - Always validate playbooks in non-production environments
- **Use AWX surveys** - For dynamic variable input when needed
- **Monitor execution** - Review logs for warnings and ensure idempotent behavior
- **Schedule updates** - Use AWX scheduling for regular maintenance tasks

## 📋 Notes
- All playbooks use `become: yes` for privilege escalation
- Docker deployments target `/opt/services/<service_name>` directories
- Playbooks are designed to be idempotent (safe to re-run)
- Error handling includes `ignore_errors` where appropriate for robustness

