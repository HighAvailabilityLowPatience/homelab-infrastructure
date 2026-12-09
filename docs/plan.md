# Phased checklist

Work one phase at a time. Record evidence and dates locally; stop at missing information rather than inventing configuration.

## Phase 1 — Architecture and inventory (first milestone)

- [ ] Review the five VMID-known records and identify the separate NFS/Nextcloud VM against current read-only evidence; date every verification.
- [ ] Map High to its node IP; inventory the second node and confirm management URLs.
- [ ] Resolve VM103/104 identity and VM104 dual addressing; confirm VM101 purpose/template status.
- [ ] Check MonitorVM disk usage and agree a separate cleanup action if still full.
- [ ] Confirm remaining service owners, dependencies, and NFS/Nextcloud storage and tunnel details.
- [ ] Review architecture, inventory, and prioritized gaps together.

Done when every documented machine has a confirmed identity or an explicit assigned follow-up, and the user has reviewed the map. No deployment is required for this milestone.

## Phase 2 — Capture existing operation

- [ ] Capture sanitized Compose/systemd/Windows service definitions and startup order.
- [ ] Clarify log-forwarding scope and Windows agent; verify NFS collection and document the missing-forwarding implementation task.
- [ ] Identify Jenkins deployment API independently from Demo API and Python integration API; capture jobs, targets and retry behavior.
- [ ] Record volumes, persistence, backup requirements, image versions and secret references.
- [ ] Select one authoritative lifecycle definition per workload using the deployment template.
- [ ] Locate Jenkins home/jobs/config and identify distro versus snap Docker ownership.

Done when a second operator can explain how each workload starts without guessing.

## Phase 3 — Reproducible host and shared service setup

- [ ] Choose a Terraform provider/version and protected state backend only after inventory review.
- [ ] Map/import existing VMs; review a plan showing no unintended creation/replacement/destruction.
- [ ] Draft and test bootstrap and shared service changes on an agreed noncritical target.

Done when adoption is reviewed and manual changes have a documented rollback.

## Phase 4 — One application deployment

- [ ] Pick one application; fill its deployment record and capture its real definition.
- [ ] Pin its source/image, validate persistence, deploy manually, then verify and roll back in a controlled test.
- [ ] Repeat for remaining workloads only after the first works.

## Phase 5 — Jenkins health and bounded remediation

- [ ] Implement read-only SSH checks with host-key verification, timeouts, and least privilege.
- [ ] Test healthy/unhealthy/SSH-failure cases without remediation.
- [ ] Enable one allowlisted redeploy attempt with cooldown, lock, audit output, and post-check.
- [ ] Stop and notify on repeated failure; test that no VM operation is reachable.

## Phase 6 — Recovery

- [ ] Confirm backup storage, coverage, schedule, retention, encryption and recovery objectives.
- [ ] Rehearse isolated Proxmox restore using the separate recovery checklist.
- [ ] Record evidence and update procedures before declaring recovery ready.
