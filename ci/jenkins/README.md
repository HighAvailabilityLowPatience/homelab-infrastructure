# Jenkins orchestration — planned

Existing behavior, user-confirmed December 9, 2026: Jenkins runs on VM104 OS, SSHs into dev VM for service checks, and calls an unidentified deployment API for redeployment. Exact jobs/targets, API endpoint/auth and retry policy need capture. Do not conflate this API with Demo API or Python integration API. The bounded policy below describes intended future behavior, not verified existing limits.

Capture existing jobs before replacing anything. A future pipeline should select an allowlisted workload, resolve its lifecycle record, run the read-only SSH check, and invoke bounded remediation only when explicitly enabled. Use Jenkins credential references, host-key verification, concurrency locks, timeouts and sanitized logs.

Start with checks only; test healthy, unhealthy, unreachable, concurrent-run and failed-post-check outcomes. Keep application deployment logic in its authoritative definition. No Jenkinsfile is supplied until real commands, credentials references and targets are known. Proxmox restore must be a separate deliberate operator procedure.

The [service runbook](../../services/jenkins/README.md) records the supplied December 9 inspection. Anonymous jobs API 403 requires authentication and is not a health failure. No job name/configuration was supplied and successful build execution remains unverified; capture those before implementing or replacing pipelines.
