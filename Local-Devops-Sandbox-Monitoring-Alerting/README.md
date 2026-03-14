# 🖥️ DevOps Monitoring Sandbox

> **A fully automated, all-in-one local sandbox for learning DevOps monitoring & alerting.**
> Pre-configured with Prometheus, Grafana, Node Exporter, and Alertmanager — up and running in a single command.

![Stack](https://img.shields.io/badge/Prometheus-v2.51-orange?logo=prometheus)
![Stack](https://img.shields.io/badge/Grafana-v10.4-yellow?logo=grafana)
![Stack](https://img.shields.io/badge/Alertmanager-v0.27-red)
![Stack](https://img.shields.io/badge/Ubuntu-22.04-blue?logo=ubuntu)
![License](https://img.shields.io/badge/license-MIT-green)

---

## 📋 Table of Contents

- [Overview](#-overview)
- [Architecture](#-architecture)
- [Prerequisites](#-prerequisites)
- [Quick Start (Vagrant)](#-quick-start-vagrant)
- [Manual Install (No Vagrant)](#-manual-install-no-vagrant)
- [Repository Structure](#-repository-structure)
- [What Gets Installed](#-what-gets-installed)
- [Accessing the Stack](#-accessing-the-stack)
- [Pre-configured Alerts](#-pre-configured-alerts)
- [Grafana Dashboards](#-grafana-dashboards)
- [Testing & Triggering Alerts](#-testing--triggering-alerts)
- [Customization Guide](#-customization-guide)
- [Troubleshooting](#-troubleshooting)
- [Learning Exercises](#-learning-exercises)
- [Contributing](#-contributing)

---

## 🔍 Overview

This sandbox provisions a complete monitoring stack on a local virtual machine (or bare-metal Ubuntu). It is designed for:

- **DevOps students** learning infrastructure observability
- **SREs** practicing alert tuning and dashboard design
- **Teams** needing a reference implementation for Prometheus + Grafana
- **Interview prep** for DevOps/SRE roles

### What you get out-of-the-box

| Component | Purpose | Port |
|-----------|---------|------|
| **Prometheus** | Metrics collection & storage | `9090` |
| **Grafana** | Visualization & dashboards | `3000` |
| **Node Exporter** | Host metrics (CPU/RAM/Disk/Net) | `9100` |
| **Alertmanager** | Alert routing & deduplication | `9093` |

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────┐
│                   VM: devops-sandbox                     │
│                  (Ubuntu 22.04, 2 vCPU, 2GB RAM)        │
│                                                         │
│  ┌─────────────────┐     scrapes     ┌───────────────┐  │
│  │  Node Exporter  │◄────────────────│  Prometheus   │  │
│  │   :9100         │                 │   :9090       │  │
│  └─────────────────┘                 └──────┬────────┘  │
│                                             │ fires     │
│  ┌─────────────────┐                 ┌──────▼────────┐  │
│  │    Grafana      │────queries──────│ Alertmanager  │  │
│  │   :3000         │                 │   :9093       │  │
│  └─────────────────┘                 └───────────────┘  │
│                                                         │
└─────────────────────────────────────────────────────────┘
        ▲             ▲             ▲             ▲
      :9090          :3000         :9093         :9100
      (host)         (host)        (host)        (host)
```

---

## ✅ Prerequisites

### Option A – Vagrant (Recommended)

| Tool | Version | Download |
|------|---------|----------|
| VirtualBox | 6.1+ | [virtualbox.org](https://www.virtualbox.org/wiki/Downloads) |
| Vagrant | 2.3+ | [vagrantup.com](https://www.vagrantup.com/downloads) |
| Git | any | [git-scm.com](https://git-scm.com) |
| RAM | 4 GB free | — |
| Disk | 5 GB free | — |

### Option B – Direct Install (Ubuntu Only)

- Ubuntu 20.04 or 22.04 (local or cloud VM)
- `sudo` access
- Internet connectivity

---

## 🚀 Quick Start (Vagrant)

### Step 1 – Clone the Repository

```bash
git clone https://github.com/YOUR_USERNAME/devops-monitoring-sandbox.git
cd devops-monitoring-sandbox
```

### Step 2 – Start the VM

```bash
vagrant up
```

> ⏳ First run downloads the Ubuntu box (~600 MB) and installs all components.
> This takes **5–10 minutes** depending on your internet speed.

You will see coloured progress output as each component installs. When finished:

```
============================================================
 DevOps Monitoring Sandbox is READY!
============================================================
 Grafana      → http://localhost:3000  (admin / admin123)
 Prometheus   → http://localhost:9090
 Alertmanager → http://localhost:9093
 Node Exporter→ http://localhost:9100/metrics
============================================================
```

### Step 3 – Open the Dashboards

| URL | What You'll See |
|-----|----------------|
| http://localhost:3000 | Grafana (login: `admin` / `admin123`) |
| http://localhost:9090 | Prometheus UI & query explorer |
| http://localhost:9093 | Alertmanager UI |
| http://localhost:9100/metrics | Raw Node Exporter metrics |

### Step 4 – SSH Into the VM (Optional)

```bash
vagrant ssh
```

### Useful Vagrant Commands

```bash
vagrant up        # Start VM
vagrant halt      # Shutdown VM (preserves state)
vagrant suspend   # Suspend VM to disk
vagrant resume    # Resume suspended VM
vagrant reload    # Restart and re-provision
vagrant destroy   # Delete VM completely
vagrant status    # Show VM state
```

---

## 💻 Manual Install (No Vagrant)

If you are on Ubuntu 20.04/22.04 and want to install directly:

```bash
# 1. Clone the repo
git clone https://github.com/YOUR_USERNAME/devops-monitoring-sandbox.git
cd devops-monitoring-sandbox

# 2. Make scripts executable
chmod +x install.sh scripts/*.sh

# 3. Run the installer (requires root)
sudo bash install.sh
```

The installer will:
1. Update apt packages
2. Create dedicated service users
3. Download & install all binaries
4. Copy configuration files
5. Register and start systemd services
6. Configure UFW firewall rules

---

## 📁 Repository Structure

```
devops-monitoring-sandbox/
│
├── Vagrantfile                         # VM definition (VirtualBox + Ubuntu)
├── install.sh                          # Direct-install script (no Vagrant)
│
├── scripts/
│   ├── provision.sh                    # Main provisioner (called by Vagrant)
│   ├── status.sh                       # Health-check script
│   └── trigger_alerts.sh               # Simulate load to test alerts
│
└── configs/
    ├── prometheus/
    │   ├── prometheus.yml              # Scrape configs & alert targets
    │   └── alert_rules.yml             # 15+ pre-configured alert rules
    │
    ├── alertmanager/
    │   └── alertmanager.yml            # Routing tree, receivers, inhibitions
    │
    └── grafana/
        ├── grafana.ini                 # Grafana server config
        ├── dashboards/
        │   └── main_dashboard.json     # System overview dashboard
        └── provisioning/
            ├── datasources/
            │   └── datasource.yml      # Auto-wire Prometheus datasource
            └── dashboards/
                └── dashboards.yml      # Dashboard file-provider config
```

---

## 📦 What Gets Installed

### Prometheus v2.51.1
- Installed to: `/usr/local/bin/prometheus`
- Config: `/etc/prometheus/prometheus.yml`
- Alert rules: `/etc/prometheus/alert_rules.yml`
- Data directory: `/var/lib/prometheus`
- Retention: 30 days
- Systemd service: `prometheus.service`

### Node Exporter v1.7.0
- Installed to: `/usr/local/bin/node_exporter`
- Enabled collectors: `systemd`, `processes`
- Systemd service: `node_exporter.service`

### Alertmanager v0.27.0
- Installed to: `/usr/local/bin/alertmanager`
- Config: `/etc/alertmanager/alertmanager.yml`
- Systemd service: `alertmanager.service`

### Grafana v10.4.2
- Installed via `.deb` package
- Config: `/etc/grafana/grafana.ini`
- Credentials: `admin` / `admin123`
- Dashboards auto-provisioned from JSON
- Datasource auto-provisioned (Prometheus)

---

## 🖥️ Accessing the Stack

### Grafana – Dashboards & Visualization

1. Open http://localhost:3000
2. Login with `admin` / `admin123`
3. Navigate to **Dashboards → Monitoring → DevOps Sandbox – System Monitor**

The pre-loaded dashboard includes:
- CPU usage gauge + time-series breakdown by mode
- Memory usage gauge + breakdown (total/available/cached)
- Disk usage gauge + I/O read/write rates
- Network traffic (RX/TX per interface)
- Service health status (UP/DOWN) for all components
- System load average (1m / 5m / 15m)

### Prometheus – Metrics & Queries

Open http://localhost:9090 and try these queries in the **Graph** tab:

```promql
# CPU usage percentage
100 - (avg(irate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)

# Memory used in bytes
node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes

# Disk usage percentage for root filesystem
(1 - (node_filesystem_avail_bytes{mountpoint="/"} / node_filesystem_size_bytes{mountpoint="/"})) * 100

# Network receive rate in MB/s
rate(node_network_receive_bytes_total{device!="lo"}[5m]) / 1024 / 1024

# System load 1 minute
node_load1

# All running targets
up
```

Check active alerts at: http://localhost:9090/alerts

### Alertmanager – Alert Management

Open http://localhost:9093

- View all currently firing alerts
- See grouping and routing
- Silence specific alerts for a time window

---

## 🔔 Pre-configured Alerts

### CPU Alerts

| Alert | Condition | Severity | Duration |
|-------|-----------|----------|----------|
| `HighCPUUsage` | CPU > 80% | warning | 2m |
| `CriticalCPUUsage` | CPU > 95% | critical | 1m |
| `HighCPUIOWait` | IO wait > 20% | warning | 5m |

### Memory Alerts

| Alert | Condition | Severity | Duration |
|-------|-----------|----------|----------|
| `HighMemoryUsage` | RAM > 85% | warning | 2m |
| `CriticalMemoryUsage` | RAM > 95% | critical | 1m |
| `HighSwapUsage` | Swap > 80% | warning | 5m |

### Disk Alerts

| Alert | Condition | Severity | Duration |
|-------|-----------|----------|----------|
| `DiskSpaceWarning` | Disk > 75% | warning | 5m |
| `DiskSpaceCritical` | Disk > 90% | critical | 2m |
| `DiskWillFillIn24h` | Projected fill < 24h | warning | 30m |
| `HighDiskIOUtilization` | Disk IO > 80% | warning | 5m |

### Network Alerts

| Alert | Condition | Severity | Duration |
|-------|-----------|----------|----------|
| `HighNetworkReceive` | RX > 100 MB/s | warning | 5m |
| `NetworkInterfaceDown` | Interface down | critical | 1m |

### Service Health Alerts

| Alert | Condition | Severity | Duration |
|-------|-----------|----------|----------|
| `PrometheusDown` | Prometheus unreachable | critical | 1m |
| `NodeExporterDown` | Node Exporter unreachable | critical | 1m |
| `AlertmanagerDown` | Alertmanager unreachable | critical | 1m |
| `GrafanaDown` | Grafana unreachable | warning | 2m |
| `InstanceDown` | Any target unreachable | critical | 2m |

### System Load Alerts

| Alert | Condition | Severity | Duration |
|-------|-----------|----------|----------|
| `HighSystemLoad` | Load > 2× CPU count | warning | 5m |
| `TooManyOpenFiles` | FD usage > 80% | warning | 5m |

---

## 📊 Grafana Dashboards

### Main Dashboard: "DevOps Sandbox – System Monitor"

Panels included:

1. **CPU Usage %** – Gauge (green/yellow/red thresholds)
2. **Memory Usage %** – Gauge
3. **Disk Usage %** – Gauge
4. **Prometheus Status** – Stat panel (UP/DOWN)
5. **Node Exporter Status** – Stat panel
6. **Alertmanager Status** – Stat panel
7. **CPU Usage by Mode** – Time series (user/system/iowait/total)
8. **System Load Average** – Time series (1m/5m/15m)
9. **Memory Breakdown** – Time series (total/available/used/cached)
10. **Disk I/O** – Time series (read/write bytes per second)
11. **Network Traffic** – Time series (RX/TX per interface)

### Importing Additional Community Dashboards

1. Go to **Dashboards → Import** in Grafana
2. Enter any of these community dashboard IDs:
   - `1860` – Node Exporter Full (most comprehensive)
   - `13978` – Node Exporter for Prometheus Dashboard EN v20201010
   - `11074` – Node Exporter for Prometheus Dashboard
   - `8919` – Node Exporter Quick Look

---

## 🧪 Testing & Triggering Alerts

### Using the Built-in Test Script

SSH into the VM first:

```bash
vagrant ssh
```

Then run:

```bash
# Test all stress scenarios
bash /opt/monitoring/scripts/trigger_alerts.sh all

# Test only CPU
bash /opt/monitoring/scripts/trigger_alerts.sh cpu

# Test only memory
bash /opt/monitoring/scripts/trigger_alerts.sh memory

# Test only disk
bash /opt/monitoring/scripts/trigger_alerts.sh disk
```

### Manual CPU Stress (inside VM)

```bash
# Install stress-ng
sudo apt install -y stress-ng

# Stress 2 CPU cores at 90% for 3 minutes
stress-ng --cpu 2 --cpu-load 90 --timeout 180
```

### Manual Memory Pressure

```bash
# Allocate 1.2GB for 2 minutes
stress-ng --vm 1 --vm-bytes 1200M --timeout 120
```

### Manual Disk Fill

```bash
# Write 500 MB test file
dd if=/dev/urandom of=/tmp/test.dat bs=1M count=500 status=progress

# Clean up after test
rm /tmp/test.dat
```

### Verify Alerts Are Firing

1. Open http://localhost:9090/alerts — should show alerts in `PENDING` or `FIRING` state
2. Open http://localhost:9093 — alerts will appear in Alertmanager
3. Open Grafana — gauge panels will turn yellow/red

### Check Service Health

```bash
vagrant ssh
bash /opt/monitoring/scripts/status.sh
```

---

## ⚙️ Customization Guide

### Change Alert Thresholds

Edit `configs/prometheus/alert_rules.yml`, then reload Prometheus:

```bash
# Inside VM
curl -X POST http://localhost:9090/-/reload
```

Example – change CPU warning threshold from 80% to 70%:

```yaml
- alert: HighCPUUsage
  expr: |
    100 - (avg by(instance) (irate(node_cpu_seconds_total{mode="idle"}[5m])) * 100) > 70
```

### Add Email Notifications

Edit `configs/alertmanager/alertmanager.yml` and uncomment the email_configs block:

```yaml
receivers:
  - name: "critical-receiver"
    email_configs:
      - to: "your-team@company.com"
        send_resolved: true
```

Then reload Alertmanager:

```bash
curl -X POST http://localhost:9093/-/reload
```

### Add Slack Notifications

```yaml
receivers:
  - name: "service-receiver"
    slack_configs:
      - api_url: "https://hooks.slack.com/services/T00/B00/XXXX"
        channel: "#devops-alerts"
        send_resolved: true
        title: "{{ .CommonAnnotations.summary }}"
        text: "{{ range .Alerts }}{{ .Annotations.description }}\n{{ end }}"
```

### Add a New Scrape Target

Edit `configs/prometheus/prometheus.yml`:

```yaml
scrape_configs:
  - job_name: "my_app"
    static_configs:
      - targets: ["192.168.56.20:8080"]
        labels:
          app: "my-application"
          env: "sandbox"
```

### Modify VM Resources

Edit `Vagrantfile`:

```ruby
vb.memory = "4096"   # 4 GB RAM
vb.cpus   = 4        # 4 CPUs
```

Then apply: `vagrant reload`

---

## 🔧 Troubleshooting

### VM won't start

```bash
# Check VirtualBox status
VBoxManage list runningvms

# Destroy and recreate
vagrant destroy -f
vagrant up
```

### Service not running

```bash
vagrant ssh

# Check status
systemctl status prometheus
systemctl status grafana-server
systemctl status alertmanager
systemctl status node_exporter

# View logs
journalctl -u prometheus -n 50 --no-pager
journalctl -u grafana-server -n 50 --no-pager

# Restart a service
sudo systemctl restart prometheus
```

### Grafana shows "No data"

1. Confirm Node Exporter is running: http://localhost:9100/metrics
2. Check Prometheus targets: http://localhost:9090/targets — all should be `UP`
3. In Grafana, go to **Configuration → Data Sources → Prometheus → Test**
4. Ensure you are looking at the correct time range (last 1h)

### Port already in use on host

Edit `Vagrantfile` and change `host:` port numbers:

```ruby
config.vm.network "forwarded_port", guest: 3000, host: 3001  # Changed to 3001
```

### Config validation

```bash
vagrant ssh

# Validate Prometheus config
promtool check config /etc/prometheus/prometheus.yml

# Validate alert rules
promtool check rules /etc/prometheus/alert_rules.yml

# Validate Alertmanager config
amtool check-config /etc/alertmanager/alertmanager.yml
```

### Re-apply configuration after changes

```bash
# Reload Prometheus config without restart
curl -X POST http://localhost:9090/-/reload

# Reload Alertmanager config without restart
curl -X POST http://localhost:9093/-/reload

# Restart Grafana (required for ini changes)
sudo systemctl restart grafana-server
```

---

## 📚 Learning Exercises

Complete these exercises to deepen your understanding:

### Beginner

- [ ] Log into Grafana and explore the pre-built dashboard
- [ ] Run a basic PromQL query in Prometheus UI: `up`
- [ ] Trigger a CPU alert and observe it in both Prometheus and Alertmanager
- [ ] Explore Node Exporter metrics at http://localhost:9100/metrics

### Intermediate

- [ ] Create a custom Grafana dashboard panel showing uptime: `node_time_seconds - node_boot_time_seconds`
- [ ] Modify a CPU alert threshold and reload Prometheus config without restarting
- [ ] Import community dashboard ID `1860` (Node Exporter Full)
- [ ] Add a new alert rule for high network traffic
- [ ] Create an alert silence in Alertmanager UI

### Advanced

- [ ] Configure Alertmanager to send real email notifications
- [ ] Add a second scrape target (run a second Node Exporter on a different port)
- [ ] Write a recording rule to pre-compute expensive queries
- [ ] Set up alert grouping/inhibition rules to reduce noise
- [ ] Implement a Grafana annotation when deployments occur
- [ ] Export and version control a Grafana dashboard as JSON

---

## 📜 License

MIT License — free to use, modify, and share.

---

## 🤝 Contributing

1. Fork this repository
2. Create a feature branch: `git checkout -b feature/add-redis-exporter`
3. Commit changes: `git commit -m "feat: add Redis exporter"`
4. Push and open a Pull Request

### Ideas for contributions

- Add Redis, MySQL, or NGINX exporters
- Add Loki + Promtail for log aggregation
- Add Jaeger for distributed tracing
- Create Ansible playbook version
- Add Docker Compose version
- Create Terraform config for cloud deployment

---

*Built for DevOps learning. Spin it up, break things, learn from them.*
