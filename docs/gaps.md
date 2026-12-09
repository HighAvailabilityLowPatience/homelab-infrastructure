# Gaps to resolve

| Priority | Unknown / risk | Next evidence to collect |
| --- | --- | --- |
| First | MonitorVM root was 100% full | Current disk/inode usage and data owners; no automatic deletion |
| First | High-to-IP mapping and second node | Node names, IDs, guests and correct URLs |
| First | Duplicate VM103/104 identities; VM104 two addresses | VMID/IP/MAC mapping, DHCP/static configuration and planned identity correction |
| Next | Runtime ownership | Compose files, systemd units, Windows service startup, distro/snap Docker ownership |
| Next | App state and routing | Volumes, secrets references, cloudflared routes, demo-api host mapping and Node9000 ownership |
| Next | Monitoring pipeline | Scrape targets, rsyslog flows, retention and Loki/Alloy startup definitions |
| Next | Jenkins | Jobs, home, configuration, SSH targets, credentials references; Health Helper existence |
| Next | Recovery | Backup coverage, storage, schedule, retention, restore history; HA/replication |
| Later | Nextcloud | Placement, lifecycle owner, database/storage, backup and exposure requirements |
| Later | Windows identity / playground | AD status; VM101 IP, OS, purpose and template status |

Assign an owner and evidence date during Phase 1 review. Unknowns here are intentionally unresolved.
