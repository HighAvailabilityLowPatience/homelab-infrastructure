# Monitoring shared services

User-confirmed December 9, 2026: Grafana dashboards and Prometheus run directly on VM102 OS; Alloy is on VM102 but execution mode is unknown. Loki and rsyslog placement remain earlier snapshot observations. The “Loki rslog” coverage statement does not establish Loki on all VMs. Confirm exact forwarding scope, Windows agent, NFS logging gap and Loki/Alloy flow. Check disk capacity first. Capture startup units, retention, data paths, scrape targets and log routes. Docker was absent at capture; do not assume Compose ownership.

Add sanitized configuration and startup procedures only after capture. For each service document the authoritative definition path, dependencies, data directories, secret references, start/stop commands, health signal and rollback. Application deployment definitions belong under deployments; avoid duplicate ownership.
