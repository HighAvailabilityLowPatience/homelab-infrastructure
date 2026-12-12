# Lab architecture

User-confirmed software placement comes from the December 9, 2026 walkthrough. VMIDs, addresses and node details below remain from the older snapshot until checked.

```text
192.168.1.0/24 — gateway 192.168.1.1 — bridge vmbr0 (snapshot)
  Proxmox nodes .215 and .217; High-to-IP mapping unknown
    High (snapshot)
      VM100 Windows-Server .225 — Windows roles and exporter on OS
      VM101 DEV-PLAYGROUND — stopped snapshot; IP unknown
      VM102 MonitorVM .237 — Grafana and Prometheus on OS; Alloy present
      VM103 development .236 — Docker applications and cloudflared
      VM104 Jenkins .241 (+ DHCP .183 observed) — Jenkins on OS
    Other node: guest inventory unknown
  Separate NFS VM — Nextcloud in Docker; cloudflared present
    VMID, node, IP, resources, OS and storage layout unknown
```

The first management URL is `https://proxmox1.vireo.local:8006/`; the second source entry repeats it and remains unverified. Do not assign the NFS VM to a Proxmox node without evidence. HA and replication remain unknown.

Jenkins runs directly on its VM OS. It SSHs into the development VM for service health checks and talks to an API to redeploy failed services. The December 12 supplied demo-health-job script identifies Demo API as the API for Astro/change calculator checks and redeployment. It checks public status endpoints, then SSHs to dev and calls the local deployment endpoint from inside demo-api using a token read there. It allows one redeployment per affected app per run, with no cross-run cooldown. See the [job guide](../ci/jenkins/jobs/README.md); runtime success is unverified.

On the development VM, Docker runs Astro calculator, change calculator, Demo API and VSTDA agent. VSTDA and its tunnel use a separate Docker network from the Demo API tunnel network shared with both calculators. These are descriptive groupings; actual network names, tunnel identities, hostnames and ingress rules are unknown. Calculator exposure through particular routes is not confirmed.

Nextcloud runs entirely in Docker on the separate NFS VM, not the development VM. Cloudflared also runs on that VM; its execution mode and tunnel topology are unknown. The NFS role name does not establish any particular exports, mounts or storage dependencies.

Grafana provides dashboards and Prometheus runs on the monitoring VM, both directly on the OS. Alloy is present there, with execution mode unknown. Loki remains located there according to the earlier snapshot. The user's “Loki rslog” statement describes log-forwarding coverage as all VMs except NFS, but does not confirm Loki on every VM. Exact coverage, Windows agent, and rsyslog/Alloy/Loki data flow need clarification.

Windows DNS and Windows Exporter are confirmed on the Windows VM OS; Windows software/roles use no containers. SMB/DFS remain snapshot observations and AD remains unverified. Node Exporter coverage remains snapshot-only on VM103/104; no Linux Node Exporter is assigned to Windows.

VM103/104 shared hostname and machine ID in the snapshot. Use VMID + IP + MAC until verified and deliberately corrected. A separate Health Helper process remains unverified. See the [software inventory](software.md) and [follow-up gaps](gaps.md).
