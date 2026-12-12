# Monitoring VM stack

After the [Linux baseline](../../bootstrap/linux/README.md), use the supplied [monitor-stack bundle](monitor-stack/bootstrap/README.txt) for the monitoring VM's role-specific setup. The December 12, 2026 ZIP is saved here as readable files, with its script/config contents unchanged.

## Choose the right script

| Situation | Script | What it does |
| --- | --- | --- |
| Fresh replacement VM after baseline | [bootstrap-monitor.sh](monitor-stack/bootstrap/bootstrap-monitor.sh) | Installs pinned Grafana, Prometheus, Loki, Alloy and rsyslog receiver configuration. Refuses an existing custom stack or installed Grafana. |
| Existing configured stack: start services | [start-monitor-stack.sh](monitor-stack/start-monitor-stack.sh) | Starts existing services, then runs health checks. Does not install or reconfigure. |
| Existing configured stack: inspect health | [check-monitor-stack.sh](monitor-stack/check-monitor-stack.sh) | Checks services, readiness, TCP514 and Prometheus targets; lists recent remote-log files. |

On a **fresh Ubuntu24.04 x86_64 VM**, with hostname `monitor`, from the `monitor-stack/` directory:

```sh
sudo bash bootstrap/bootstrap-monitor.sh
```

After installation, check as the configured `vireogod` account:

```sh
bash check-monitor-stack.sh
```

For an already configured stack, as `vireogod`:

```sh
bash start-monitor-stack.sh
```

Do not run the installer over the current monitoring VM. Baseline readiness does not make an existing installation a fresh VM. If the baseline management account differs, the bundle creates `vireogod` but does not give it a password, SSH keys or sudo rights. Use an existing administrator to run checks as that account as described in the bundle README; the start script requires sudo access for system services.

## Contents and operation

- `monitor-stack/bootstrap/config/`: rsyslog TCP514 receiver and per-source files, Alloy processing/local Loki forwarding, Loki filesystem storage and seven-day retention, Prometheus scrape targets, Grafana datasource/dashboard provisioning.
- `monitor-stack/bootstrap/units/`: Prometheus system service and Alloy/Loki user services. Installer enables user lingering so the user services can start without login. Grafana/rsyslog use package services.
- `monitor-stack/bootstrap/dashboards/`: file-provisioned centralized-logs dashboard.
- `monitor-stack/bootstrap/README.txt`: version pins, installation requirements, data omissions and supplied inspection findings.

The bundle reports configs captured from the monitoring VM. That supplied evidence identifies Alloy/Loki as user services under `vireogod`; it is not a new live inspection by this repository update. Older inventory observations remain historical.

## Before calling it ready

Confirm available disk space, pinned package/release availability, monitoring IP and intended firewall access. The installer changes packages, files, permissions and services; it is not transactional and cannot automatically undo a partial failure. It validates configurations and compares downloaded executable hashes with captured hashes.

This is a fresh installation, **not a data restore**: historical logs/metrics, Alloy positions, Grafana database/accounts, secrets, UI-created content and custom plugins/settings are not restored. It does not change VM networking, DNS, firewall rules or sender configuration. Arrange `.237` without duplicate IPs, or deliberately update senders. Baseline rules should not forward the receiver's logs back to itself.

The captured Prometheus targets are preserved, including router `.1:9100`, reported down by the supplied inspection. The checker fails if any target is down. It does not automatically add every VM; review scrape coverage separately. File modification times do not prove successful sender delivery: send a baseline marker from a sender and confirm it arrives in the received logs and expected dashboard.

Validation before saving: archive paths checked, extracted contents compared byte-for-byte, Bash syntax checked, dashboard JSON parsed, links and whitespace checked. No scripts were executed on a VM; fresh installation and reboot remain untested. No raw logs, home archives, credentials or keys are included.
