# Monitoring shared services

VM102: Prometheus, Grafana, rsyslog, Loki and Alloy observed. Check disk capacity first. Capture startup units, retention, data paths, scrape targets and log routes. Docker was absent at capture; do not assume Compose ownership.

Add sanitized configuration and startup procedures only after capture. For each service document the authoritative definition path, dependencies, data directories, secret references, start/stop commands, health signal and rollback. Application deployment definitions belong under deployments; avoid duplicate ownership.
