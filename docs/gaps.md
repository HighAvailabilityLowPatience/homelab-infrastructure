# Gaps to resolve

| Priority | Unknown / risk | Next evidence to collect |
| --- | --- | --- |
| First | MonitorVM root was 100% full | Current disk/inode usage and data owners; no automatic deletion |
| First | High-to-IP mapping and second node | Node names, IDs, guests and correct URLs |
| First | Duplicate VM103/104 identities; VM104 two addresses | VMID/IP/MAC mapping, DHCP/static configuration and planned identity correction |
| Next | Runtime ownership | Compose files, systemd units, Windows service startup, distro/snap Docker ownership |
| Next | App state and routing | Volumes, secrets references, cloudflared routes, demo-api host mapping and Node9000 ownership |
| Next | Monitoring pipeline | Scrape targets, retention, Alloy execution mode and Loki/Alloy/rsyslog flow; clarify ambiguous “Loki rslog” wording and Windows agent |
| Next | NFS logging gap | Verify current collection on NFS VM, then plan/configure missing forwarding as a separate authorized implementation task; no installation performed here |
| Next | Unidentified software | Locate additional Grafana instances and Python integration API; keep separate from Jenkins deployment API |
| Next | Jenkins on host OS | Captured script identifies Demo API, Astro/change targets, SSH and retry behavior; verify job environment/SSH host-key policy, API implementation/locking, cross-run cooldown requirements, package/release/overrides/plugins, safe build evidence and tested off-VM backup/recovery; home /var/lib/jenkins and systemd startup reported Dec9; Health Helper existence |
| Next | Recovery | Backup coverage, storage, schedule, retention, restore history; HA/replication |
| First | NFS/Nextcloud VM identity | VMID, node, IP, OS, resources, NFS role, exports/mounts; do not infer storage layout |
| Next | Nextcloud on NFS VM | Docker definitions, database/storage, startup, health, backup/recovery and tunnel topology |
| Later | Windows identity / playground | AD status; VM101 IP, OS, purpose and template status |

Assign an owner and evidence date during Phase 1 review. Unknowns here are intentionally unresolved.
