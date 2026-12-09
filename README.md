# homelab-infrastructure

A working home for understanding, documenting, and eventually operating the lab. Application source can stay in its own repositories; this repository records placement, dependencies, deployment definitions, health checks, and recovery procedures.

**Start here:** complete [Phase 1: architecture and inventory](docs/plan.md). The first milestone is a reviewed map of what exists, not an automated rebuild.

## Lab at a glance

The supplied THE LAB snapshot describes two Proxmox nodes and five VMs on node `High`: Windows services, a stopped playground, monitoring, development applications, and Jenkins. The network is `192.168.1.0/24`. Nextcloud is requested but has no confirmed placement.

These are historical observations, not live verified state. No host has been accessed or changed for this foundation. See [source and provenance](docs/source.md), [architecture](docs/architecture.md), [inventory](inventory/lab.json), and [gaps](docs/gaps.md).

## Repository map

| Folder | Purpose |
| --- | --- |
| `docs/` | Architecture, phased work, uncertainties, operating rules |
| `inventory/` | Machine-readable snapshot with explicit unknowns |
| `infrastructure/terraform/` | Future deliberate adoption of existing resources |
| `bootstrap/` | Future Linux and Windows host setup |
| `services/` | Shared host service configuration and startup documentation |
| `deployments/` | Per-application deployment ownership and lifecycle records |
| `health/` | Read-only checks and bounded application remediation |
| `ci/jenkins/` | Future Jenkins orchestration |
| `recovery/proxmox/` | Separate, deliberate VM backup and restore procedures |

Each folder contains guidance or a template. There are no functional Terraform resources, deploy scripts, or Jenkins jobs yet: required definitions have not been captured.

## Working rules

- Existing VMs must be adopted/imported deliberately; never implicitly recreated.
- Assign one authoritative lifecycle definition to each workload. Jenkins invokes it rather than maintaining a competing deployment definition.
- Keep secrets, Terraform state, backups, raw host dumps, Jenkins home, and tunnel credentials out of Git. Use secret-store references only.
- Separate application redeployment from VM restore. Automatic health remediation must never restore or rebuild a VM.
- Review the diff and secret exposure before any future publication. This foundation contains private network details. The user explicitly approved publication to this public repository on December 9, 2026 and plans to make it private separately. Review future additions for secrets before publication.
