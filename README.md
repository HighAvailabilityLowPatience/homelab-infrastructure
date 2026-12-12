# homelab-infrastructure

This repository is the operating reference for the homelab: what runs where, how machines and shared services are configured, how applications are deployed and updated, and how failures are detected and recovered from. Application source code can remain in separate repositories; deployment records here connect that code to its runtime environment.

The repository is designed to cover the full lifecycle:

- Document Proxmox nodes, VMs, networking, application placement, and dependencies.
- Define infrastructure in Terraform and deliberately adopt existing VMs before managing changes.
- Configure Linux and Windows hosts, shared services, and startup behavior.
- Deploy and update applications through one authoritative lifecycle definition per workload.
- Use Jenkins to run SSH health checks and a bounded application redeploy when appropriate.
- Maintain separate operator-controlled Proxmox backup and restore procedures.

**Current contents:** architecture and inventory, a [Linux baseline script](bootstrap/linux/README.md), the captured [Jenkins health job](ci/jenkins/jobs/README.md), and service/deployment/recovery guides. Terraform resources, Windows baseline automation and application deployment definitions are still to be added.

## Find your way around

| Directory | What is inside |
| --- | --- |
| [docs/](docs/) | [Architecture](docs/architecture.md), a [phased checklist](docs/plan.md), [known gaps](docs/gaps.md), a [software inventory](docs/software.md), and [inventory source details](docs/source.md). |
| [inventory/](inventory/) | [lab.json](inventory/lab.json), containing the documented network, Proxmox nodes, five VMID-known VMs plus the separately confirmed NFS/Nextcloud VM, historical observations, and user-confirmed software. The [inventory guide](inventory/README.md) explains unknown values and verification fields. |
| [infrastructure/](infrastructure/) | [terraform/](infrastructure/terraform/), with guidance for selecting a provider and state backend, importing existing VMs, and reviewing plans before making changes. |
| [bootstrap/](bootstrap/) | [linux/](bootstrap/linux/) and [windows/](bootstrap/windows/), with the Linux baseline script and Windows host setup guidance. |
| [services/](services/) | Shared service documentation grouped into [windows/](services/windows/) for DNS, file services, and management; [monitoring/](services/monitoring/) for the monitoring stack installer, captured configs, dashboard, and start/health scripts; [jenkins/](services/jenkins/) for the fresh-VM installer and Jenkins service runbook; and [development/](services/development/) for container runtime, tunnels, and host utilities. Each guide identifies configuration and startup details to capture. |
| [deployments/](deployments/) | Application-specific placement notes and a reusable [lifecycle template](deployments/TEMPLATE.md) for source revisions, images, dependencies, ports, storage, secret references, deployment commands, health checks, and rollback. |
| [health/](health/) | [checks/](health/checks/) defines the requirements for read-only SSH checks. [remediation/](health/remediation/) defines limited application redeployment, including locking, cooldown, timeout, post-check, and escalation. |
| [ci/](ci/) | [jenkins/](ci/jenkins/), describing how future pipelines will coordinate checks and invoke existing application deployment definitions. Jenkins host configuration belongs in `services/jenkins/`. |
| [recovery/](recovery/) | [proxmox/](recovery/proxmox/), containing a backup and restore rehearsal checklist covering backup verification, isolated restore targets, data validation, cutover, and rollback. VM restore is a deliberate operator action, separate from application remediation. |

### Application folders

Each folder currently contains a README describing known placement and missing deployment details:

| Folder | Application |
| --- | --- |
| [deployments/demo-api/](deployments/demo-api/) | API container on the development VM; host port mapping remains unconfirmed. |
| [deployments/vstda-agent/](deployments/vstda-agent/) | VSTDA agent on the development VM; image and port observations are recorded, with tunnel routes still to confirm. |
| [deployments/change-calculator/](deployments/change-calculator/) | Change calculator on the development VM. |
| [deployments/astro-calculator/](deployments/astro-calculator/) | Astro calculator, recorded under the container name `astro_calc`, on the development VM. |
| [deployments/nextcloud/](deployments/nextcloud/) | Nextcloud runs in Docker on a separate NFS VM; VM identity, storage and supporting services need documentation. |

The root `.gitignore` excludes common secret files, Terraform state and local configuration, backups, and runtime data.

## Using the repository

Start with the [architecture overview](docs/architecture.md) and [inventory](inventory/lab.json), then follow the [phased checklist](docs/plan.md). The first milestone is to verify machine identities, service placement, and the [known gaps](docs/gaps.md). Inventory entries distinguish historical observations from user-confirmed software details, with unknowns marked explicitly; they are not a live status report.

When documenting an application, use the [lifecycle template](deployments/TEMPLATE.md) and identify one authoritative deployment definition. Jenkins and remediation should invoke that definition. Record persistent data, startup dependencies, verification, and rollback alongside it.

Existing VMs require planned adoption/import before Terraform management. Keep credentials, state, backups, and tunnel secrets outside Git; store only references to the secret source.
