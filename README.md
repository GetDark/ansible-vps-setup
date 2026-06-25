# ansible-vps-setup

Ansible playbooks for bootstrapping and maintaining a production VPS: Docker, nginx, UFW hardening, node_exporter, deploy user, SSL, and automation scripts.

## Structure

```
ansible-vps-setup/
├── inventory/hosts.yml          # Target servers
├── group_vars/all.yml           # Shared variables
├── playbooks/
│   ├── bootstrap-server.yml     # Full server setup (roles below)
│   ├── configure-nginx.yml      # Virtual hosts + certbot SSL
│   └── deploy-app.yml           # Pull image → restart → healthcheck
├── roles/
│   ├── common/    → UFW, SSH hardening, deploy user, base packages
│   ├── docker/    → Docker CE + Compose + daemon config
│   ├── nginx/     → nginx install + config template
│   └── monitoring/→ node_exporter as systemd service
└── scripts/
    ├── backup.sh       # PostgreSQL dump + configs, retention 7d
    ├── healthcheck.sh  # HTTP probe + SSL expiry + disk alert → Telegram
    └── cleanup.sh      # Docker prune + log rotation
```

## Quick Start

```bash
# 1. Edit inventory
vim inventory/hosts.yml   # set YOUR_SERVER_IP

# 2. Edit variables
vim group_vars/all.yml    # set timezone, deploy_user, etc.

# 3. Bootstrap (one time)
ansible-playbook -i inventory/hosts.yml playbooks/bootstrap-server.yml

# 4. Configure nginx + SSL
ansible-playbook -i inventory/hosts.yml playbooks/configure-nginx.yml \
  -e "app_domain=yourdomain.com"

# 5. Deploy app
ansible-playbook -i inventory/hosts.yml playbooks/deploy-app.yml \
  -e "app_image=ghcr.io/getdark/demo-app:abc123" \
  -e "GIT_SHA=abc123"
```

## What gets installed

| Component | Purpose |
|-----------|---------|
| curl, git, htop, unzip | Base tools |
| UFW | Firewall (deny all in, allow 22/80/443) |
| SSH hardening | PasswordAuthentication off, no X11 |
| Deploy user | Non-root user with passwordless sudo |
| Docker CE + Compose | Container runtime |
| nginx | Reverse proxy with gzip, custom log format |
| node_exporter | Prometheus metrics at :9100 |

## Cron setup

```bash
# backup — daily 03:00
0 3 * * * /root/ansible-vps-setup/scripts/backup.sh >> /var/log/backup.log 2>&1

# healthcheck — every 15 min
*/15 * * * * /root/ansible-vps-setup/scripts/healthcheck.sh >> /var/log/healthcheck.log 2>&1

# cleanup — Sunday 04:00
0 4 * * 0 /root/ansible-vps-setup/scripts/cleanup.sh >> /var/log/cleanup.log 2>&1
```
