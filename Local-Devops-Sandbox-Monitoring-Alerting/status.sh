#!/usr/bin/env bash
# =============================================================================
# status.sh – Check health of all monitoring services
# =============================================================================

GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'; NC='\033[0m'
BOLD='\033[1m'

echo -e "\n${BOLD}╔══════════════════════════════════════════╗${NC}"
echo -e "${BOLD}║   DevOps Sandbox – Service Health Check  ║${NC}"
echo -e "${BOLD}╚══════════════════════════════════════════╝${NC}\n"

check_service() {
  local name=$1 port=$2
  local status
  status=$(systemctl is-active "$name" 2>/dev/null || echo "not-found")
  if [[ "$status" == "active" ]]; then
    echo -e "  ${GREEN}✓${NC} ${BOLD}${name}${NC} (port ${port}) → ${GREEN}RUNNING${NC}"
  else
    echo -e "  ${RED}✗${NC} ${BOLD}${name}${NC} (port ${port}) → ${RED}${status^^}${NC}"
  fi
}

check_url() {
  local name=$1 url=$2
  if curl -sf "$url" >/dev/null 2>&1; then
    echo -e "  ${GREEN}✓${NC} ${name} endpoint → ${GREEN}OK${NC}"
  else
    echo -e "  ${RED}✗${NC} ${name} endpoint → ${RED}UNREACHABLE${NC}"
  fi
}

echo -e "${BOLD}Services:${NC}"
check_service "node_exporter"  "9100"
check_service "prometheus"     "9090"
check_service "alertmanager"   "9093"
check_service "grafana-server" "3000"

echo -e "\n${BOLD}HTTP Endpoints:${NC}"
check_url "Node Exporter metrics" "http://localhost:9100/metrics"
check_url "Prometheus UI"         "http://localhost:9090/-/healthy"
check_url "Alertmanager UI"       "http://localhost:9093/-/healthy"
check_url "Grafana UI"            "http://localhost:3000/api/health"

echo -e "\n${BOLD}Prometheus Targets:${NC}"
if curl -sf "http://localhost:9090/api/v1/targets" 2>/dev/null | python3 -m json.tool 2>/dev/null | grep -E '"health"' | sort | uniq -c; then
  true
else
  echo "  (Prometheus not reachable)"
fi

echo -e "\n${BOLD}Active Alerts:${NC}"
ALERTS=$(curl -sf "http://localhost:9093/api/v2/alerts" 2>/dev/null || echo "[]")
if [[ "$ALERTS" == "[]" || -z "$ALERTS" ]]; then
  echo -e "  ${GREEN}✓${NC} No active alerts"
else
  echo "$ALERTS" | python3 -c "
import sys, json
alerts = json.load(sys.stdin)
for a in alerts:
    name = a.get('labels', {}).get('alertname', 'Unknown')
    sev  = a.get('labels', {}).get('severity', 'unknown')
    print(f'  ! {name} [{sev}]')
" 2>/dev/null || echo "  (Could not parse alerts)"
fi

echo ""
echo -e "${BOLD}Quick Links:${NC}"
echo "  Grafana      → http://localhost:3000  (admin / admin123)"
echo "  Prometheus   → http://localhost:9090"
echo "  Alertmanager → http://localhost:9093"
echo ""
