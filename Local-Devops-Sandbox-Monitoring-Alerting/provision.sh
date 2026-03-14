#!/usr/bin/env bash
# =============================================================================
# DevOps Monitoring Sandbox – Provisioning Script
# Installs: Prometheus, Grafana, Node Exporter, Alertmanager
# =============================================================================
set -euo pipefail

# ── Versions ─────────────────────────────────────────────────────────────────
PROMETHEUS_VERSION="2.51.1"
NODE_EXPORTER_VERSION="1.7.0"
ALERTMANAGER_VERSION="0.27.0"
GRAFANA_VERSION="10.4.2"

# ── Colours ───────────────────────────────────────────────────────────────────
GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
info()    { echo -e "${GREEN}[INFO]${NC}  $*"; }
section() { echo -e "\n${YELLOW}══════ $* ══════${NC}"; }

# ─────────────────────────────────────────────────────────────────────────────
section "System Update & Dependencies"
apt-get update -qq
apt-get install -y -qq \
    curl wget unzip tar gnupg2 software-properties-common \
    apt-transport-https ca-certificates adduser libfontconfig1

# ─────────────────────────────────────────────────────────────────────────────
section "Creating Service Users"
for user in prometheus alertmanager node_exporter; do
  id "$user" &>/dev/null || useradd --no-create-home --shell /bin/false "$user"
  info "User $user ready"
done

# ─────────────────────────────────────────────────────────────────────────────
section "Installing Node Exporter v${NODE_EXPORTER_VERSION}"
NE_URL="https://github.com/prometheus/node_exporter/releases/download/v${NODE_EXPORTER_VERSION}/node_exporter-${NODE_EXPORTER_VERSION}.linux-amd64.tar.gz"
wget -q "$NE_URL" -O /tmp/node_exporter.tar.gz
tar -xzf /tmp/node_exporter.tar.gz -C /tmp
mv /tmp/node_exporter-${NODE_EXPORTER_VERSION}.linux-amd64/node_exporter /usr/local/bin/
chown node_exporter:node_exporter /usr/local/bin/node_exporter
rm -rf /tmp/node_exporter*

cat > /etc/systemd/system/node_exporter.service <<EOF
[Unit]
Description=Prometheus Node Exporter
After=network.target

[Service]
User=node_exporter
Group=node_exporter
Type=simple
ExecStart=/usr/local/bin/node_exporter \\
  --collector.systemd \\
  --collector.processes \\
  --web.listen-address=:9100
Restart=on-failure
RestartSec=5s

[Install]
WantedBy=multi-user.target
EOF
info "Node Exporter installed"

# ─────────────────────────────────────────────────────────────────────────────
section "Installing Prometheus v${PROMETHEUS_VERSION}"
PROM_URL="https://github.com/prometheus/prometheus/releases/download/v${PROMETHEUS_VERSION}/prometheus-${PROMETHEUS_VERSION}.linux-amd64.tar.gz"
wget -q "$PROM_URL" -O /tmp/prometheus.tar.gz
tar -xzf /tmp/prometheus.tar.gz -C /tmp
PROM_DIR="/tmp/prometheus-${PROMETHEUS_VERSION}.linux-amd64"

mv "${PROM_DIR}/prometheus" /usr/local/bin/
mv "${PROM_DIR}/promtool"   /usr/local/bin/
chown prometheus:prometheus /usr/local/bin/{prometheus,promtool}

mkdir -p /etc/prometheus /var/lib/prometheus
cp /opt/monitoring/configs/prometheus/prometheus.yml     /etc/prometheus/
cp /opt/monitoring/configs/prometheus/alert_rules.yml    /etc/prometheus/
chown -R prometheus:prometheus /etc/prometheus /var/lib/prometheus
rm -rf /tmp/prometheus*

cat > /etc/systemd/system/prometheus.service <<EOF
[Unit]
Description=Prometheus Monitoring System
After=network.target

[Service]
User=prometheus
Group=prometheus
Type=simple
ExecStart=/usr/local/bin/prometheus \\
  --config.file=/etc/prometheus/prometheus.yml \\
  --storage.tsdb.path=/var/lib/prometheus \\
  --storage.tsdb.retention.time=30d \\
  --web.listen-address=:9090 \\
  --web.enable-lifecycle \\
  --web.enable-admin-api
Restart=on-failure
RestartSec=5s

[Install]
WantedBy=multi-user.target
EOF
info "Prometheus installed"

# ─────────────────────────────────────────────────────────────────────────────
section "Installing Alertmanager v${ALERTMANAGER_VERSION}"
AM_URL="https://github.com/prometheus/alertmanager/releases/download/v${ALERTMANAGER_VERSION}/alertmanager-${ALERTMANAGER_VERSION}.linux-amd64.tar.gz"
wget -q "$AM_URL" -O /tmp/alertmanager.tar.gz
tar -xzf /tmp/alertmanager.tar.gz -C /tmp
AM_DIR="/tmp/alertmanager-${ALERTMANAGER_VERSION}.linux-amd64"

mv "${AM_DIR}/alertmanager" /usr/local/bin/
mv "${AM_DIR}/amtool"       /usr/local/bin/
chown alertmanager:alertmanager /usr/local/bin/{alertmanager,amtool}

mkdir -p /etc/alertmanager /var/lib/alertmanager
cp /opt/monitoring/configs/alertmanager/alertmanager.yml /etc/alertmanager/
chown -R alertmanager:alertmanager /etc/alertmanager /var/lib/alertmanager
rm -rf /tmp/alertmanager*

cat > /etc/systemd/system/alertmanager.service <<EOF
[Unit]
Description=Prometheus Alertmanager
After=network.target

[Service]
User=alertmanager
Group=alertmanager
Type=simple
ExecStart=/usr/local/bin/alertmanager \\
  --config.file=/etc/alertmanager/alertmanager.yml \\
  --storage.path=/var/lib/alertmanager \\
  --web.listen-address=:9093
Restart=on-failure
RestartSec=5s

[Install]
WantedBy=multi-user.target
EOF
info "Alertmanager installed"

# ─────────────────────────────────────────────────────────────────────────────
section "Installing Grafana v${GRAFANA_VERSION}"
GF_URL="https://dl.grafana.com/oss/release/grafana_${GRAFANA_VERSION}_amd64.deb"
wget -q "$GF_URL" -O /tmp/grafana.deb
dpkg -i /tmp/grafana.deb
rm /tmp/grafana.deb

# Apply Grafana configuration
cp /opt/monitoring/configs/grafana/grafana.ini /etc/grafana/grafana.ini

# Copy provisioning configs
cp -r /opt/monitoring/configs/grafana/provisioning/datasources/* /etc/grafana/provisioning/datasources/
cp -r /opt/monitoring/configs/grafana/provisioning/dashboards/*  /etc/grafana/provisioning/dashboards/

# Copy dashboard JSON
mkdir -p /var/lib/grafana/dashboards
cp /opt/monitoring/configs/grafana/dashboards/*.json /var/lib/grafana/dashboards/
chown -R grafana:grafana /var/lib/grafana/dashboards /etc/grafana/provisioning

info "Grafana installed"

# ─────────────────────────────────────────────────────────────────────────────
section "Enabling & Starting Services"
systemctl daemon-reload
for svc in node_exporter prometheus alertmanager grafana-server; do
  systemctl enable  "$svc"
  systemctl restart "$svc"
  sleep 2
  if systemctl is-active --quiet "$svc"; then
    info "$svc → RUNNING ✓"
  else
    echo "WARNING: $svc failed to start. Check: journalctl -u $svc"
  fi
done

# ─────────────────────────────────────────────────────────────────────────────
section "Firewall (UFW)"
ufw --force enable
ufw allow ssh
ufw allow 9090/tcp  # Prometheus
ufw allow 3000/tcp  # Grafana
ufw allow 9093/tcp  # Alertmanager
ufw allow 9100/tcp  # Node Exporter
info "Firewall rules applied"

# ─────────────────────────────────────────────────────────────────────────────
section "Health Check"
sleep 5
echo ""
echo "  Service Status:"
for svc in node_exporter prometheus alertmanager grafana-server; do
  STATUS=$(systemctl is-active "$svc" 2>/dev/null || echo "failed")
  printf "  %-20s → %s\n" "$svc" "$STATUS"
done

echo ""
echo -e "${GREEN}Provisioning complete! Sandbox is ready.${NC}"
echo ""
echo "  Grafana      → http://192.168.56.10:3000  (admin / admin123)"
echo "  Prometheus   → http://192.168.56.10:9090"
echo "  Alertmanager → http://192.168.56.10:9093"
echo ""
