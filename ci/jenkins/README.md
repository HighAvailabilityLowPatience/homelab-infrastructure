# Jenkins orchestration — planned

Existing behavior, user-confirmed December 9, 2026: Jenkins runs on VM104 OS, SSHs into dev VM for service checks, and calls an unidentified deployment API for redeployment. The shell command, exact targets, API endpoint/auth and retry policy need capture. Do not conflate this API with Demo API or Python integration API. The bounded policy below describes intended future behavior, not verified existing limits.

Capture existing jobs before replacing anything. A future pipeline should select an allowlisted workload, resolve its lifecycle record, run the read-only SSH check, and invoke bounded remediation only when explicitly enabled. Use Jenkins credential references, host-key verification, concurrency locks, timeouts and sanitized logs.

Start with checks only; test healthy, unhealthy, unreachable, concurrent-run and failed-post-check outcomes. Keep application deployment logic in its authoritative definition. No Jenkinsfile is supplied until real commands, credentials references and targets are known. Proxmox restore must be a separate deliberate operator procedure.

The [service runbook](../../services/jenkins/README.md) records the supplied December 9 inspection. Anonymous jobs API 403 requires authentication and is not a health failure. The later user-supplied job settings below identify the job; successful build execution remains unverified.

## Current job settings

User-confirmed December 12, 2026; not independently live checked.

| Setting | Current value |
| --- | --- |
| Configured jobs | 1 |
| Job | `demo-health-job` |
| Type | Freestyle |
| Enabled | Yes |
| Schedule | `H/2 * * * *` — every two minutes |
| Build action | Shell command |
| Source control | None configured |
| Concurrent builds | Disabled |
| Post-build actions | None configured |

The shell command body has not been supplied. The name and schedule do not establish which services are checked, how the deployment API is called, or whether recent builds succeeded. Capture the command, target allowlist, credential references, timeouts, retries/cooldown and safe build evidence next. Disabled concurrent builds is a job setting, not proof of a lock shared across jobs or external redeployment callers.
