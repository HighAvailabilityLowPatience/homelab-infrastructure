# Jenkins jobs and orchestration

The captured [demo-health-job script](jobs/demo-health-job.sh) uses Demo API to check and recover the Astro and change calculators. It does not recover Demo API itself. See the [script guide](jobs/README.md) for behavior, configuration and limits, and the [service runbook](../../services/jenkins/README.md) for Jenkins startup, health, backup and recovery.

The script was supplied December 12, 2026. It has been saved for version control, not installed or executed by this repository. Jenkins remains configured with an inline shell build action and no source control; switching it to this repository copy is a separate change. Successful builds remain unverified.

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

The command is now captured under `jobs/`. Disabled concurrent builds prevents overlap for this job, but does not establish a lock across other jobs or API callers. No Jenkinsfile or server configuration change is included.
