# Development shared services

VM103: snap Docker, containerd, webhook, node_exporter, SSH, rsyslog and cron observed. Capture runtime owners, sanitized Compose definitions, mounts, tunnel routes and restart behavior.

Add sanitized configuration and startup procedures only after capture. For each service document the authoritative definition path, dependencies, data directories, secret references, start/stop commands, health signal and rollback. Application deployment definitions belong under deployments; avoid duplicate ownership.
