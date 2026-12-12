#!/usr/bin/env bash
# Read-only checks. A ready application does not prove every sender is delivering.
set -euo pipefail
if [[ $(hostname -s) != monitor || $(id -un) != vireogod ]]; then
  echo 'Run this on the monitor VM as vireogod (without sudo).' >&2
  exit 1
fi
export XDG_RUNTIME_DIR="/run/user/$(id -u)"
export DBUS_SESSION_BUS_ADDRESS="unix:path=$XDG_RUNTIME_DIR/bus"
failed=0
for unit in rsyslog prometheus grafana-server; do
  printf '%s: ' "$unit"
  systemctl is-active "$unit.service" || failed=1
done
for unit in loki alloy; do
  printf '%s (user service): ' "$unit"
  systemctl --user is-active "$unit.service" || failed=1
done

check_http() {
  local name=$1 url=$2 attempt
  for attempt in {1..30}; do
    if curl --fail --silent --show-error --max-time 2 "$url" > /dev/null 2>&1; then
      printf '%s HTTP check: OK\n' "$name"
      return 0
    fi
    sleep 1
  done
  printf '%s HTTP check: FAILED (%s)\n' "$name" "$url" >&2
  failed=1
}
check_http Loki http://127.0.0.1:3100/ready
check_http Alloy http://127.0.0.1:12345/-/ready
check_http Prometheus http://127.0.0.1:9090/-/ready
check_http Grafana http://127.0.0.1:3000/api/health

if ss -ltnH | awk '$4 ~ /:514$/ {found=1} END {exit !found}'; then
  echo 'rsyslog TCP listener on port 514: OK'
else
  echo 'rsyslog TCP listener on port 514: MISSING' >&2
  failed=1
fi

echo 'Prometheus target health (DOWN targets also fail this check):'
if ! curl --fail --silent --show-error --max-time 5 \
  http://127.0.0.1:9090/api/v1/targets | python3 -c '
import json, sys
d = json.load(sys.stdin)
if d.get("status") != "success":
    sys.exit("Prometheus API did not return success")
targets = d["data"]["activeTargets"]
for t in targets:
    labels = t.get("labels", {})
    print("{} {}: {} {}".format(labels.get("job", "?"), labels.get("instance", "?"), t["health"], t.get("lastError", "")))
sys.exit(0 if targets and all(t["health"] == "up" for t in targets) else 1)
'; then
  failed=1
fi

echo 'Most recently modified remote log files (mtime is not proof of delivery):'
python3 - <<'PY'
from pathlib import Path
from datetime import datetime
files = []
for p in Path('/var/log/remote/by-source').rglob('*.log'):
    stat = p.stat()
    files.append((stat.st_mtime, stat.st_size, str(p)))
for modified, size, name in sorted(files, reverse=True)[:6]:
    print(datetime.fromtimestamp(modified).astimezone().isoformat(timespec='seconds'), size, name)
PY
exit "$failed"
