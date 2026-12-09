# Jenkins orchestration — planned

Capture existing jobs before replacing anything. A future pipeline should select an allowlisted workload, resolve its lifecycle record, run the read-only SSH check, and invoke bounded remediation only when explicitly enabled. Use Jenkins credential references, host-key verification, concurrency locks, timeouts and sanitized logs.

Start with checks only; test healthy, unhealthy, unreachable, concurrent-run and failed-post-check outcomes. Keep application deployment logic in its authoritative definition. No Jenkinsfile is supplied until real commands, credentials references and targets are known. Proxmox restore must be a separate deliberate operator procedure.
