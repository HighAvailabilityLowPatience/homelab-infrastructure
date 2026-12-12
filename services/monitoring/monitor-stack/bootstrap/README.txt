MONITOR VM BOOTSTRAP — captured December 12, 2026

PURPOSE
Build the discovered stack on a fresh Ubuntu 24.04 x86_64 VM even when
none of its custom systemd services exist. This is an installation script,
not a backup restore. No installation was performed on the live monitor VM.

USE
1. Extract the complete bundle on the replacement VM.
2. Set its hostname to monitor if needed: sudo hostnamectl set-hostname monitor
3. Run: sudo bash bootstrap/bootstrap-monitor.sh
4. As vireogod, run: bash check-monitor-stack.sh

The bootstrap creates vireogod if absent, without a password or SSH key.
To check from an existing administrator login:
  sudo -iu vireogod bash /absolute/path/to/check-monitor-stack.sh
Ensure the script's directory is readable/traversable by vireogod.

WHAT THE SCRIPT CREATES
- Grafana 13.2.1 and rsyslog 8.2312.0-3ubuntu9.4 through signed APT repositories.
- Alloy 1.20.0, Loki 3.7.8, Prometheus 3.6.0 from upstream release archives.
  Extracted executable hashes must match the inspected VM exactly.
- Existing custom Prometheus system service and Alloy/Loki user services.
- User lingering so Alloy/Loki run at boot without an interactive login.
- The current rsyslog TCP 514 receiver and source-IP-based log routing.
- Log-directory ACLs allowing Alloy's vireogod account to read incoming files.
- Loki filesystem storage, 7-day retention and current resource limits.
- Alloy file matching, labeling, timestamp parsing and local Loki forwarding.
- Actual active Prometheus configuration, not the stale /etc/prometheus copy.
- Monitor Loki Grafana datasource and file-provisioned Monitoring dashboard(s).

READ THE SOURCE
bootstrap-monitor.sh contains the package, download, permission, validation,
service installation and startup commands. config/ contains captured configs;
units/ contains the exact custom service definitions; dashboards/ contains
the file-provisioned dashboard JSON. Grafana and rsyslog use package units.

LIMITS
- Requires internet access and the pinned versions to remain available.
  Unavailable packages or nonmatching hashes fail; no automatic substitution.
- Refuses existing custom installations or an installed Grafana package.
  It is deliberately not an upgrade or live-server repair tool.
- Creates empty storage. Does not restore logs, Loki indexes/chunks,
  Prometheus history, Alloy read positions, Grafana database/accounts,
  UI-created dashboards/data sources, secrets or custom Grafana plugins/settings.
- Only file-provisioned Grafana content was exported. Grafana's health endpoint
  did not authorize enumeration of its full database configuration.
- Does not install exporters or configure sender VMs, DNS, network interfaces,
  VM hypervisor autostart or firewall rules. To replace the existing receiver,
  arrange the old address 192.168.1.237 without creating an IP conflict, or
  update senders. Permit TCP 514 from intended senders and TCP 3000 for UI access.
- The observed router metrics target 192.168.1.1:9100 was down. It is preserved,
  so the health checker reports failure while that target remains down.
- Not transactional: a failed installation may leave packages/files installed.
  Review the error and partial state before retrying. No automatic rollback.

VALIDATION
Bash syntax checks passed locally. The source configurations were collected
from the live VM. A fresh-VM installation and reboot have NOT been tested.

NOTABLE LIVE FINDING
Prometheus reported NeedDaemonReload=yes during inspection. No daemon reload
was performed on the live VM. The bootstrap loads the captured on-disk unit;
its launch arguments agree with the inspected running service.

OFFICIAL GRAFANA INSTALLATION REFERENCE
https://grafana.com/docs/grafana/latest/setup-grafana/installation/debian/
