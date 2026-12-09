# Deliberate VM backup and restore

Backup coverage, storage, schedule and successful restore history are unknown. This is a rehearsal template, not an executable restore procedure. Never call it from application health remediation.

Before a restore:

- [ ] Identify incident, VMID/IP/MAC, operator and explicit restore decision.
- [ ] Confirm a usable backup, timestamp, integrity, storage access and required keys outside Git.
- [ ] Record expected data loss (RPO), downtime (RTO), application data dependencies and current VM state.
- [ ] Select an isolated target, compatible storage/network and unused VMID. Prevent duplicate IP/MAC/hostname and tunnel activation.
- [ ] Preserve current disks and document rollback before any overwrite.
- [ ] Write and review exact version-appropriate Proxmox steps from the real environment; do not guess commands.

During rehearsal: restore to the isolated target, verify boot, disks, application data, service health and identity. Record elapsed time and evidence. Only reconnect production networking after a deliberate cutover decision. Record outcome, rollback/cleanup steps and lessons. A successful backup job is not evidence of a tested restore.
