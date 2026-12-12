#!/usr/bin/env bash
# Recreate the inspected stack on a fresh Ubuntu 24.04 amd64 monitor VM.
# Run with sudo. Does not restore historical data or Grafana's database.
set -euo pipefail
[[ $EUID == 0 ]] || { echo 'Run with sudo.' >&2; exit 1; }
source /etc/os-release
[[ $ID == ubuntu && $VERSION_ID == 24.04 && $(uname -m) == x86_64 ]] || {
  echo 'Requires Ubuntu 24.04, x86_64.' >&2; exit 1;
}
[[ $(hostname -s) == monitor ]] || { echo 'Set the replacement VM hostname to monitor first.' >&2; exit 1; }
base=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# Refuse to overwrite an existing installation. There is no force option.
for path in /home/vireogod/log-stack /home/vireogod/prometheus_install \
  /etc/systemd/system/prometheus.service /etc/rsyslog.d/10-remote-server.conf \
  /home/vireogod/.config/systemd/user/alloy.service \
  /home/vireogod/.config/systemd/user/loki.service; do
  [[ ! -e $path ]] || { echo "Existing installation found: $path; stopping." >&2; exit 1; }
done
if dpkg-query -W -f='${Status}' grafana 2>/dev/null | grep -q 'install ok installed'; then
  echo 'Grafana is already installed; stopping to preserve its setup.' >&2
  exit 1
fi
if ! id vireogod >/dev/null 2>&1; then
  useradd --create-home --shell /bin/bash vireogod
fi
[[ $(getent passwd vireogod | cut -d: -f6) == /home/vireogod ]] || exit 1
umask 022
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
apt-get update
apt-get install -y ca-certificates curl unzip acl python3

# Official signed Grafana APT repository. Exact versions; no latest fallback.
install -d -m 0755 /etc/apt/keyrings
curl --fail --location --retry 3 https://apt.grafana.com/gpg-full.key \
  -o "$scratch/grafana.asc"
install -m 0644 "$scratch/grafana.asc" /etc/apt/keyrings/grafana.asc
echo 'deb [signed-by=/etc/apt/keyrings/grafana.asc] https://apt.grafana.com stable main' \
  > /etc/apt/sources.list.d/grafana.list
apt-get update
apt-get install -y grafana=13.2.1 rsyslog=8.2312.0-3ubuntu9.4

fetch() { curl --fail --location --retry 3 "$1" -o "$2"; }
fetch https://github.com/grafana/alloy/releases/download/v1.20.0/alloy-linux-amd64.zip "$scratch/alloy.zip"
fetch https://github.com/grafana/loki/releases/download/v3.7.8/loki-linux-amd64.zip "$scratch/loki.zip"
fetch https://github.com/prometheus/prometheus/releases/download/v3.6.0/prometheus-3.6.0.linux-amd64.tar.gz "$scratch/prometheus.tar.gz"
unzip -q "$scratch/alloy.zip" -d "$scratch/alloy"
unzip -q "$scratch/loki.zip" -d "$scratch/loki"
tar -xzf "$scratch/prometheus.tar.gz" -C "$scratch"
prom="$scratch/prometheus-3.6.0.linux-amd64"
# Compare extracted executables against hashes read directly from monitor.
verify() { printf '%s  %s\n' "$1" "$2" | sha256sum --check --status; }
verify b026d0efbbc531e9ecec0ac3a5d09be68a678038ccd36c6bb201ea963f6c84a7 "$scratch/alloy/alloy-linux-amd64"
verify d66e393e2e1b3ab6162c02c00e8320a20de3a253c68f749c674f6e03bb329b69 "$scratch/loki/loki-linux-amd64"
verify c42fd52086894fc772bc418dd4526a37b083bc80c3e61c4f1a740fdd95924091 "$prom/prometheus"
verify 3e7460d042ddc03c69bf9234c8495c0097d8533cef8add1e2ca04a4f9953488e "$prom/promtool"

install -d /home/vireogod/log-stack/{bin,data/alloy,data/loki} \
  /home/vireogod/prometheus_install/{prometheus,prometheus_data} \
  /home/vireogod/.config/systemd/user
install -m 0755 "$scratch/alloy/alloy-linux-amd64" /home/vireogod/log-stack/bin/alloy
install -m 0755 "$scratch/loki/loki-linux-amd64" /home/vireogod/log-stack/bin/loki
cp -a "$prom/." /home/vireogod/prometheus_install/prometheus/
install -m 0644 "$base/config/config.alloy" "$base/config/loki.yaml" /home/vireogod/log-stack/
install -m 0644 "$base/config/prometheus.yml" /home/vireogod/prometheus_install/prometheus/prometheus.yml
install -m 0644 "$base/units/"{alloy,loki}.service /home/vireogod/.config/systemd/user/
chown -R vireogod:vireogod /home/vireogod/log-stack /home/vireogod/prometheus_install /home/vireogod/.config
install -m 0644 "$base/units/prometheus.service" /etc/systemd/system/prometheus.service

install -d -o syslog -g syslog -m 0750 /var/log/remote /var/log/remote/by-source
setfacl -m u:vireogod:rx,d:u:vireogod:rx /var/log/remote /var/log/remote/by-source
install -m 0644 "$base/config/10-remote-server.conf" /etc/rsyslog.d/10-remote-server.conf
install -d -m 0755 /etc/grafana/provisioning/{datasources,dashboards} \
  /var/lib/grafana/dashboards/monitor-logs
install -o root -g grafana -m 0644 "$base/config/monitor-loki.yaml" /etc/grafana/provisioning/datasources/
install -o root -g grafana -m 0644 "$base/config/monitor-logs.yaml" /etc/grafana/provisioning/dashboards/
for dashboard in "$base"/dashboards/*.json; do
  [[ -e $dashboard ]] || continue
  install -o root -g grafana -m 0644 "$dashboard" /var/lib/grafana/dashboards/monitor-logs/
done

# Validate before loading the new units.
rsyslogd -N1
runuser -u vireogod -- /home/vireogod/prometheus_install/prometheus/promtool \
  check config /home/vireogod/prometheus_install/prometheus/prometheus.yml
runuser -u vireogod -- /home/vireogod/log-stack/bin/alloy validate /home/vireogod/log-stack/config.alloy
runuser -u vireogod -- /home/vireogod/log-stack/bin/loki \
  -config.file=/home/vireogod/log-stack/loki.yaml -verify-config=true

systemctl daemon-reload
loginctl enable-linger vireogod
account_uid=$(id -u vireogod)
systemctl start "user@$account_uid.service"
as_user() {
  runuser -u vireogod -- env XDG_RUNTIME_DIR="/run/user/$account_uid" \
    DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$account_uid/bus" "$@"
}
as_user systemctl --user daemon-reload
as_user systemctl --user enable --now loki.service alloy.service
systemctl enable rsyslog.service prometheus.service grafana-server.service
systemctl restart rsyslog.service
systemctl start prometheus.service
systemctl restart grafana-server.service
echo 'Stack installed. Run check-monitor-stack.sh as vireogod to verify health.'
echo 'Restore Grafana accounts and historical data separately if required.'
