# Development shared services

User-confirmed December 9, 2026: VM103 Docker runs Astro calculator, change calculator, Demo API and VSTDA agent. Nextcloud runs on a separate NFS VM. Cloudflared is present; the VSTDA Docker network is separate from the network shared by the Demo API tunnel and both calculators. Actual names and routes are unknown. Snapshot-only host utilities include containerd, node_exporter, SSH, rsyslog and cron; webhook is excluded from tracked application scope, not asserted removed. Capture runtime owners, sanitized Compose definitions, mounts, tunnel routes and restart behavior.

Add sanitized configuration and startup procedures only after capture. For each service document the authoritative definition path, dependencies, data directories, secret references, start/stop commands, health signal and rollback. Application deployment definitions belong under deployments; avoid duplicate ownership.
