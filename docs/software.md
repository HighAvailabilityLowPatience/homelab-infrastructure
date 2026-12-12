# Software inventory

Placements and modes marked confirmed come from the December 9, 2026 user walkthrough, not live inspection. Older observations remain labeled. The [JSON inventory](../inventory/lab.json) holds the same distinctions.

| Software | Purpose and placement | Execution / connectivity | Missing answers |
| --- | --- | --- | --- |
| Jenkins | Service checks and redeployment; Jenkins VM (VM104) | Confirmed host OS; SSH to dev VM; talks to deployment API | [Service runbook](../services/jenkins/README.md): Dec9 systemd/home/port/readiness observations; [job script](../ci/jenkins/jobs/README.md) captured Dec12: Demo API checks/redeploys Astro/change; package/release, runtime/build validation, API implementation/locking and tested backup/restore still missing |
| Docker | Application runtime; dev VM (VM103) and separate NFS VM | Confirmed on both hosts | Installation ownership, versions, Compose definitions, startup and restart policies |
| Astro calculator / change calculator | Calculator apps; dev VM | Confirmed Docker; share network with Demo API tunnel | Source/images, actual network names, ingress, config and persistence |
| Demo API | Demo API workload; dev VM | Confirmed Docker and Cloudflare tunnel; network shared with calculators | Host mapping, routes, lifecycle definition; relationship to historical host Node9000 unknown |
| VSTDA agent | VSTDA workload; dev VM | Confirmed Docker and tunnel on separate VSTDA network | Network/tunnel identities, routes, pinned image and lifecycle definition |
| Nextcloud | Nextcloud application; separate NFS VM | Confirmed entirely Docker; cloudflared also on host | VM identity, topology, database, storage, mounts, lifecycle definition |
| Cloudflare Tunnel / cloudflared | Tunnel connectivity; dev and NFS VMs | Locations confirmed; dev container mode from snapshot; NFS execution mode unknown | Tunnel IDs, ingress/hostnames, network names, startup and credential references |
| Grafana | Dashboards; monitoring VM (VM102) | Confirmed host OS | Datasources, dashboards, provisioning and persistence; additional instances unidentified |
| Prometheus | Metrics; monitoring VM | Confirmed host OS | Scrape targets, configuration, retention and storage |
| Grafana Alloy | Monitoring/log collection; monitoring VM | Placement confirmed; execution mode unknown | Pipeline, config and startup ownership |
| Loki | Log backend; monitoring VM | Earlier snapshot only; mode unknown | Current placement/mode, retention, storage and Alloy/rsyslog flow |
| rsyslog / log forwarding | User describes all VMs except NFS | Exact scope and Windows agent unconfirmed | Clarify “Loki rslog”; verify NFS coverage and missing forwarding |
| Windows DNS | DNS; Windows Server VM100 | Confirmed Windows OS; no containers | Configuration, zones, dependencies and health checks |
| Windows Exporter | Windows metrics; VM100 | Confirmed Windows OS; port9182 from snapshot | Configuration, startup, scrape coverage and updates |
| Node Exporter | Linux host metrics | Snapshot on VM103/104; current coverage/mode unknown | Confirm hosts and startup; do not assign Linux Node Exporter to Windows |
| SMB/DFS | Windows file services; VM100 | Snapshot observation; Windows roles run on OS | Current roles, shares, permissions and data recovery; AD unverified |

For each tracked component, still capture installation/configuration, startup owner, health signal, update/rollback procedure, persistent data, backups and recovery. Use the [workload template](../deployments/TEMPLATE.md) for applications rather than duplicating lifecycle definitions.

Webhook is excluded from the tracked application checklist at the user's request. Its historical observation does not mean it was uninstalled or disabled. The supplied Jenkins job identifies Demo API as its deployment API. Python integration API and additional Grafana instances remain unidentified.
