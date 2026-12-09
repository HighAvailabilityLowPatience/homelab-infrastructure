# Windows shared services

VM100: DNS, SMB/DFS, SSH, WinRM and windows_exporter observed; AD unverified. Capture role configuration and dependencies without exporting credentials.

Add sanitized configuration and startup procedures only after capture. For each service document the authoritative definition path, dependencies, data directories, secret references, start/stop commands, health signal and rollback. Application deployment definitions belong under deployments; avoid duplicate ownership.
