# Docker Infrastructure Stacks

This directory contains Docker Compose stacks that form the core infrastructure services. Each stack is designed to be deployed independently and can be managed via Ansible playbooks or manually.

## 🏗️ Architecture Overview

The stacks work together to provide a complete infrastructure:
- **Traefik** acts as the reverse proxy and SSL termination point
- **Monitoring Stack** provides observability for all services
- **Cloudflare DDNS** maintains dynamic DNS records
- **qBittorrent** provides torrenting capabilities with VPN

## 📦 Docker Stacks

### **traefik/**
**Purpose**: Reverse proxy with automatic SSL certificates and dynamic routing.

**Key Features**:
- Automatic HTTPS redirection and SSL certificate management via Let's Encrypt
- Cloudflare DNS challenge for wildcard certificates
- Docker service discovery and automatic routing
- Web UI dashboard for monitoring

**Ports**:
- `80` - HTTP (redirects to HTTPS)
- `443` - HTTPS

**Configuration Files**:
- `docker-compose.yml` - Container definition
- `traefik.yml` - Static configuration (entry points, providers)
- `dynamic.yml` - Dynamic routing rules and middleware
- `.env` - Environment variables (Cloudflare API token)

---

### **monitoring-stack/**
**Purpose**: Complete monitoring and observability stack using Prometheus ecosystem.

**Components**:
- **Prometheus** - Metrics collection and storage
- **Grafana** - Visualization and dashboards
- **cAdvisor** - Container metrics collection

**Ports**:
- `9090` - Prometheus web interface
- `3000` - Grafana web interface (admin/admin)
- `9222` - cAdvisor web interface

**Configuration**:
- `docker-compose.yml` - Multi-service stack definition
- `prometheus.yml` - Scraping targets and rules (includes node exporters on various hosts)

**Default Credentials**:
- Grafana: `admin` / `admin` (change immediately after first login)

---

### **cloudflare-ddns/**
**Purpose**: Dynamic DNS updater for Cloudflare-managed domains.

**Features**:
- Automatically updates DNS A records with current public IP
- Supports multiple domains and records

**Configuration**:
- `docker-compose.yml` - Simple single-container service
- `Dockerfile` - Custom image build with update script
- `cloudflare.sh` - Core update script with API integration
- `entrypoint.sh` - Container entry point
- `.env` - API credentials and domain configuration

**Notes**: No exposed ports - runs as background service.

---

### **qbittorrent/**
**Purpose**: Torrent client with integrated VPN for secure downloading.

**Architecture**:
- **Gluetun** - VPN container using WireGuard
- **qBittorrent** - Torrent client running through VPN network

**Key Features**:
- All torrent traffic routed through VPN for privacy
- Web UI for torrent management
- Volume mounts for persistent configuration and downloads

**Ports**:
- `8080` - qBittorrent Web UI (accessible through VPN)

**Configuration**:
- `docker-compose.yml` - Dual-container setup with service networking
- `.env` - WireGuard VPN configuration (private key, endpoints, etc.)
- `.env.example` - Template for VPN configuration
- Volume mounts: `./config` (app data), `/mnt/nfs_share/SVARBUSFAILAI/movies` (downloads)

**Networks**: Uses `service:gluetun` networking (qBittorrent runs in VPN container's network namespace)

## 🚀 Deployment

### Manual Deployment
```bash
# Navigate to stack directory
cd traefik/

# Start services
docker-compose up -d

# View logs
docker-compose logs -f

# Stop services
docker-compose down
```

### Ansible Deployment (Recommended)
Use the corresponding Ansible playbooks in `../ansible/playbooks/configuration-management/`:
- `deploy-traefik.yml`
- `deploy-monitoring-stack.yml`
- `deploy-cloudflare-ddns.yml`
- `deploy-qbittorrent.yml`

### Prerequisites
- Docker Engine installed
- Docker Compose plugin
- Sufficient disk space for container images and volumes
- Network connectivity for image pulls

## 🔧 Configuration Notes

### Environment Variables
- Most stacks use `.env` files for sensitive configuration
- These can be overridden by Ansible variables or AWX credentials
- Never commit `.env` files to version control on public repo

### Volumes
- Persistent data uses named volumes or bind mounts
- Backup important volumes regularly
- Monitor disk usage for log accumulation

### Security
- Change default credentials immediately (especially Grafana)
- Use strong API tokens for Cloudflare integration
- Keep container images updated via `update_docker_deployments.yml`

## 📊 Monitoring Integration

All stacks expose metrics for monitoring:
- Traefik metrics available at `/metrics` endpoint
- Prometheus scrapes cAdvisor and node exporters
- Grafana dashboards can be imported for visualization

## 🔄 Updates

Use `ansible/playbooks/update-management/update_docker_deployments.yml` to:
- Pull latest container images
- Recreate containers with updates
