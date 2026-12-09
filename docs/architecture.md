# Architecture snapshot

```text
192.168.1.0/24 — gateway 192.168.1.1 — documented bridge vmbr0
  Proxmox nodes: 192.168.1.215 and 192.168.1.217
    High (mapping to node IP unknown)
      VM100 Windows-Server      .225   DNS / SMB / DFS / management
      VM101 DEV-PLAYGROUND     unknown stopped snapshot
      VM102 MonitorVM           .237   metrics / dashboards / logs
      VM103 development         .236   application containers / tunnels
      VM104 Jenkins             .241   also DHCP .183 observed
    Other node: guest inventory unknown
  Nextcloud: planned, placement unknown
```

The first node URL is `https://proxmox1.vireo.local:8006/`; the second source entry repeats that URL, so its management name is unverified. All five documented VMs are attributed to High; do not infer which node IP High uses. HA and replication are unknown.

Monitoring records Prometheus, Grafana, rsyslog, Loki and Alloy. Scrape targets, log routes, retention, persistence, and startup ownership remain unknown. Development records two cloudflared containers; their routes and application dependencies are unknown. Do not interpret co-location as a verified dependency graph.

VM103 and VM104 share the recorded hostname `dev` and machine ID. Use VMID + IP + MAC for identification until deliberately corrected. Jenkins/Health Helper is a role description; a separate Health Helper process is unverified.

Target operating sequence: document existing resources → capture and assign lifecycle definitions → test manual deployment of one workload → add read-only SSH health → add a single bounded redeploy → separately rehearse VM restore. This is a proposed sequence, not a claim about current behavior.
