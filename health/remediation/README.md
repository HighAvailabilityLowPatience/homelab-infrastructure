# Bounded application remediation

Enable only after read-only checks are proven. Allowlist each workload and invoke its single authoritative deployment definition. Proposed initial policy: one redeploy attempt per incident, a per-workload lock, 15-minute cooldown, finite command timeout, then a readiness post-check. Confirm these limits before enabling jobs.

Record pre-check, action, revision, result and post-check without secrets. Stop and notify the operator if health is not restored, the target is unreachable, identity is uncertain, or the definition is missing. No retry loops, host rebuilds, destructive volume cleanup, Terraform apply, or Proxmox restore belong in remediation.
