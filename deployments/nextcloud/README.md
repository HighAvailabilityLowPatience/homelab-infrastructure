# Nextcloud

User-confirmed December 9, 2026: Nextcloud runs entirely in Docker on a separate NFS VM, not the development VM. Cloudflared also runs on that VM; tunnel topology and execution mode are unknown.

VMID, IP, node, OS, resources, NFS role details, exports/mounts, database, volumes and backup/recovery remain unknown. Do not infer storage dependencies from the VM's role name. Confirm log collection and plan missing forwarding after verification.

No runnable deployment definition is captured. Complete the [lifecycle template](../TEMPLATE.md) with installation/configuration, startup, health, update/rollback, data and recovery details.
