#!/usr/bin/env bash
# Run on the existing monitor VM as vireogod. Does not reinstall or reconfigure.
set -euo pipefail
if [[ $(hostname -s) != monitor || $(id -un) != vireogod ]]; then
  echo 'Run this on the monitor VM as vireogod (without sudo).' >&2
  exit 1
fi
export XDG_RUNTIME_DIR="/run/user/$(id -u)"
export DBUS_SESSION_BUS_ADDRESS="unix:path=$XDG_RUNTIME_DIR/bus"

# Starting active units is safe: systemd leaves them running.
# Each unit retains its existing executable, configuration, data and limits.
sudo systemctl start rsyslog.service
systemctl --user start loki.service
systemctl --user start alloy.service
sudo systemctl start prometheus.service
sudo systemctl start grafana-server.service

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
bash "$script_dir/check-monitor-stack.sh"
