# Jenkins shared services

User-confirmed December 9, 2026: Jenkins runs directly on VM104's OS, not Docker. It SSHs into dev VM for service health checks and calls an API to redeploy failed services. API identity, endpoint/auth, jobs, exact targets and retry behavior remain unknown. Do not identify that API as Demo API or Python integration API without evidence.

Capture Jenkins home, configuration, plugins, startup service, credentials references, backup/recovery, health and update procedures. Snapshot port8080 and dual addressing remain unverified current details. Historical distro/snap Docker observations do not imply Jenkins is containerized. Webhook is excluded from tracked application scope, not asserted removed.

Future orchestration and bounded remediation requirements live in [ci/jenkins](../../ci/jenkins/README.md) and [health/remediation](../../health/remediation/README.md).
