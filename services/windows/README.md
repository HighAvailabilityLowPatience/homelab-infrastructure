# Windows shared services

User-confirmed December 9, 2026: DNS and Windows Exporter run on VM100 OS; Windows software/roles use no containers. SMB/DFS, SSH and WinRM remain snapshot observations; AD unverified. Linux Node Exporter is not assigned to Windows; the Windows logging agent remains unknown. Capture role configuration and dependencies without exporting credentials.

Add sanitized configuration and startup procedures only after capture. For each service document the authoritative definition path, dependencies, data directories, secret references, start/stop commands, health signal and rollback. Application deployment definitions belong under deployments; avoid duplicate ownership.
