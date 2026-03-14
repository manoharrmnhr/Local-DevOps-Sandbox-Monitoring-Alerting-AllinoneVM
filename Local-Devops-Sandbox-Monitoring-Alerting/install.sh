#!/usr/bin/env bash
# =============================================================================
# install.sh – Direct Install Script (no Vagrant required)
# Runs directly on Ubuntu 20.04 / 22.04
# Usage: sudo bash install.sh
# =============================================================================
set -euo pipefail

# Must be root
if [[ $EUID -ne 0 ]]; then
  echo "ERROR: Please run as root: sudo bash install.sh"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIGS_DIR="${SCRIPT_DIR}/configs"

# Check configs exist
if [[ ! -d "$CONFIGS_DIR" ]]; then
  echo "ERROR: configs/ directory not found. Run from the repo root."
  exit 1
fi

# Mount configs to expected path
mkdir -p /opt/monitoring
ln -sfn "${CONFIGS_DIR}"   /opt/monitoring/configs
ln -sfn "${SCRIPT_DIR}/scripts" /opt/monitoring/scripts

# Run main provisioner
bash "${SCRIPT_DIR}/scripts/provision.sh"

echo ""
echo "Installation complete!"
echo "  Grafana      → http://localhost:3000  (admin / admin123)"
echo "  Prometheus   → http://localhost:9090"
echo "  Alertmanager → http://localhost:9093"
