# demo-api

User-confirmed December 9, 2026: Demo API is confirmed in Docker on dev VM with a Cloudflare tunnel; its network is shared with both calculators and separate from VSTDA. The December 12 supplied Jenkins job identifies Demo API as the status/deployment API for the calculators; see the [job guide](../../ci/jenkins/jobs/README.md). Actual Docker network names and ingress routes remain unknown.

Snapshot: VM103; image demoapi-demo-api, container port 9000. Host mapping and host Node9000 relationship unknown.

Status: documentation only, not deployable. Complete a workload record using [the template](../TEMPLATE.md) and capture the real lifecycle definition before implementation.
