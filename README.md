# Self-Healing Infrastructure with Prometheus, Alertmanager & Ansible

This project demonstrates a self-healing infrastructure setup using Prometheus for monitoring, Alertmanager for alert management, and Ansible for automated recovery actions.

## Components

- NGINX: Sample service to monitor
- Prometheus: Monitoring and alerting
- Alertmanager: Alert routing and management
- Node Exporter: System metrics collection
- Ansible: Automation for recovery actions
- Flask Webhook Handler: Bridge between Alertmanager and Ansible

## Prerequisites

- Docker and Docker Compose
- Python 3.x
- Ansible
- Flask (`pip install flask`)

## Setup Instructions

1. Start the monitoring stack:
   ```bash
   docker-compose up -d
   ```

2. Start the webhook handler:
   ```bash
   python webhook_handler.py
   ```

## Testing the Setup

1. To simulate NGINX failure:
   ```bash
   docker stop self-healing-infra_nginx_1
   ```

2. To simulate high CPU usage:
   ```bash
   # SSH into the container and run stress test
   docker exec -it self-healing-infra_nginx_1 bash
   apt-get update && apt-get install -y stress
   stress --cpu 8 --timeout 300
   ```

## Monitoring

- Prometheus UI: http://localhost:9090
- Alertmanager UI: http://localhost:9093
- NGINX: http://localhost:80

## Alert Rules

1. NginxDown
   - Triggers when NGINX service is down for 30 seconds
   - Automatically attempts to restart the NGINX container

2. HighCPUUsage
   - Triggers when CPU usage is above 90% for 5 minutes
   - Automatically restarts the affected container to mitigate potential issues

## Logs and Monitoring

Check the logs using:
```bash
docker-compose logs -f
```

## Directory Structure

```
.
├── alertmanager/
│   └── alertmanager.yml
├── ansible/
│   └── auto-heal.yml
├── prometheus/
│   ├── prometheus.yml
│   └── rules/
│       └── alerts.yml
├── docker-compose.yml
└── webhook_handler.py
```