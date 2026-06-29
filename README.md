[English](#english) | [Русский](#русский)

---

<a name="english"></a>
# ansible-vps-setup

Ansible playbooks to bootstrap a fresh VPS from zero to production-ready in minutes.

## What it does

- Installs and configures **Docker** + Docker Compose
- Sets up **nginx** with virtual host templates (Jinja2)
- Configures **UFW** firewall rules
- Deploys **node_exporter** for Prometheus metrics
- Creates a dedicated **deploy user**

## Roles

| Role | Description |
|------|-------------|
| `common` | System packages, UFW, SSH hardening |
| `docker` | Docker CE + Compose plugin |
| `nginx` | nginx + vhost template |
| `monitoring` | node_exporter |

## Quick Start

```bash
# 1. Clone
git clone https://github.com/GetDark/ansible-vps-setup.git
cd ansible-vps-setup

# 2. Edit inventory
nano inventory/hosts.yml

# 3. Edit variables
nano group_vars/all.yml

# 4. Run
ansible-playbook playbooks/bootstrap-server.yml -i inventory/hosts.yml
```

## Playbooks

| Playbook | Description |
|----------|-------------|
| `bootstrap-server.yml` | Full server setup (all roles) |
| `configure-nginx.yml` | nginx configuration only |
| `deploy-app.yml` | Application deployment |

## Scripts

| Script | Description |
|--------|-------------|
| `scripts/backup.sh` | Backup data |
| `scripts/cleanup.sh` | Clean up old files |
| `scripts/healthcheck.sh` | Server health check |

## Requirements

- Ansible 2.14+
- Target OS: Ubuntu 22.04 / Debian 12
- SSH access with sudo privileges

---

<a name="русский"></a>
# ansible-vps-setup

Ansible-плейбуки для настройки чистого VPS от нуля до production за несколько минут.

## Что делает

- Устанавливает и настраивает **Docker** + Docker Compose
- Настраивает **nginx** с шаблонами виртуальных хостов (Jinja2)
- Конфигурирует правила фаервола **UFW**
- Разворачивает **node_exporter** для метрик Prometheus
- Создаёт выделенного **deploy-пользователя**

## Роли

| Роль | Описание |
|------|----------|
| `common` | Системные пакеты, UFW, hardening SSH |
| `docker` | Docker CE + Compose plugin |
| `nginx` | nginx + шаблон vhost |
| `monitoring` | node_exporter |

## Быстрый старт

```bash
# 1. Клонировать
git clone https://github.com/GetDark/ansible-vps-setup.git
cd ansible-vps-setup

# 2. Отредактировать инвентарь
nano inventory/hosts.yml

# 3. Отредактировать переменные
nano group_vars/all.yml

# 4. Запустить
ansible-playbook playbooks/bootstrap-server.yml -i inventory/hosts.yml
```

## Плейбуки

| Плейбук | Описание |
|---------|----------|
| `bootstrap-server.yml` | Полная настройка сервера (все роли) |
| `configure-nginx.yml` | Только конфигурация nginx |
| `deploy-app.yml` | Деплой приложения |

## Скрипты

| Скрипт | Описание |
|--------|----------|
| `scripts/backup.sh` | Резервное копирование |
| `scripts/cleanup.sh` | Очистка старых файлов |
| `scripts/healthcheck.sh` | Проверка здоровья сервера |

## Требования

- Ansible 2.14+
- Целевая ОС: Ubuntu 22.04 / Debian 12
- SSH-доступ с правами sudo
