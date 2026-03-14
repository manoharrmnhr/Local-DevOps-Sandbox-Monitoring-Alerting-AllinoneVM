#!/usr/bin/env bash
# =============================================================================
# trigger_alerts.sh – Stress-test the sandbox to trigger alerts
# Usage: bash trigger_alerts.sh [cpu|disk|memory|all]
# =============================================================================

MODE=${1:-all}

echo "╔══════════════════════════════════════════╗"
echo "║   Alert Trigger Test – DevOps Sandbox    ║"
echo "╚══════════════════════════════════════════╝"
echo ""

trigger_cpu() {
  echo "[CPU] Starting CPU stress for 3 minutes…"
  echo "      Watch: http://localhost:9090/alerts"
  if command -v stress-ng &>/dev/null; then
    stress-ng --cpu 0 --cpu-load 90 --timeout 180 &
  else
    # Pure bash CPU spinner
    for i in $(seq 1 4); do
      while true; do : ; done &
    done
    sleep 180
    kill %% 2>/dev/null || true
  fi
  echo "[CPU] Stress test complete."
}

trigger_memory() {
  echo "[MEM] Allocating ~1.5GB RAM for 2 minutes…"
  if command -v stress-ng &>/dev/null; then
    stress-ng --vm 1 --vm-bytes 1500M --timeout 120 &
  else
    python3 -c "
import time
data = bytearray(1500 * 1024 * 1024)
print('Allocated 1.5GB. Holding 120s…')
time.sleep(120)
" &
  fi
  echo "[MEM] Memory test launched (PID $!)."
}

trigger_disk() {
  echo "[DISK] Writing large test file to fill disk…"
  TESTFILE="/tmp/disk_stress_test_$(date +%s).dat"
  dd if=/dev/urandom of="$TESTFILE" bs=1M count=500 status=progress 2>&1 || true
  echo "[DISK] File written: $TESTFILE"
  echo "       To clean up: rm -f $TESTFILE"
}

case "$MODE" in
  cpu)    trigger_cpu ;;
  memory) trigger_memory ;;
  disk)   trigger_disk ;;
  all)
    trigger_cpu &
    sleep 2
    trigger_memory &
    sleep 2
    trigger_disk
    wait
    ;;
  *)
    echo "Usage: $0 [cpu|memory|disk|all]"
    exit 1
    ;;
esac

echo ""
echo "Check alerts at: http://localhost:9090/alerts"
echo "Check Grafana at: http://localhost:3000"
echo ""
