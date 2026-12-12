# demo-health-job

[demo-health-job.sh](demo-health-job.sh) is the user-supplied Jenkins shell build action, captured December 12, 2026. The recorded job is enabled, Freestyle, scheduled `H/2 * * * *` (every two minutes), with concurrent builds disabled, no SCM and no post-build actions.

## What it does

1. GET `https://demo-api.halpdemo.app/v1/apps/astro/status` and the corresponding `change` endpoint. Validate response ID, boolean `running`, and string `status`.
2. Treat `running=true/status=running` as healthy. Treat exited/created/dead containers or the exact configured-container-missing 404 response as explicitly down. Errors, malformed data and transitional states are unknown, not authorization to redeploy.
3. If either app is not healthy, wait five seconds and recheck affected apps. Require two explicit down observations before recovery; otherwise alert without deploying.
4. SSH as `vireo` to dev at `192.168.1.236`, run `docker exec -i demo-api node`, read the token from the container's `API_TOKEN_FILE`, and POST to `http://127.0.0.1:9000/v1/deployments/{astro|change}` with bearer authentication. The token stays on dev.
5. Attempt one deployment per affected app per run. Check status up to ten times, waiting three seconds between failures. Require both deployment success (`deployed`, cleanup `complete`) and externally reported running state.
6. Notify through ntfy and exit nonzero on uncertainty or failed recovery. Notification delivery failure does not hide job failure.

This monitors the calculators **through** Demo API; it does not restart Demo API or test calculator functionality beyond the API's reported container state.

## Configuration and prerequisites

The only change from the supplied script is replacing the hard-coded ntfy topic URL with required environment variable `NTFY_URL`. Set it in Jenkins job configuration using a protected value/reference; do not commit the original topic destination. Missing configuration fails before any checks. Keep shell tracing disabled and avoid printing environment/credentials.

Jenkins needs `/bin/sh`, `curl`, `jq`, `ssh`, `mktemp`, network access to the status and notification endpoints, and a temporary directory. Configure SSH credentials and verified host keys for the Jenkins service account outside Git. The supplied SSH command does not explicitly set `StrictHostKeyChecking`; verify effective configuration rather than assuming it is enforced.

The remote account needs Docker exec permission. The `demo-api` container must be running with Node supporting `fetch` and `AbortSignal.timeout`, a readable `API_TOKEN_FILE`, and the expected local API contract. No key or token values were supplied or saved. Review these prerequisites before running: this script performs deployments and notifications.

## Bounds and unresolved behavior

- Status requests: 5-second connection / 10-second total timeout. Notifications: 5 / 15 seconds.
- SSH: 10-second connection timeout and keepalive settings; no overall SSH/job wall-clock timeout is specified here.
- Deployment HTTP request: 180-second timeout. A timed-out server operation may still continue.
- One redeploy per app **per run**, not a cooldown across the every-two-minute runs. Disabled concurrent builds does not lock other callers or prevent server work surviving a timeout. API-side locking/idempotency and cross-run cooldown remain unverified.
- Initially healthy apps are left alone for the rest of that run. Both app checks precede recovery, but later actions are sequential.
- No successful Jenkins build or live recovery has been verified from the supplied script alone.

## Saved copy versus live job

This is a versioned copy, not an installed change. Jenkins still has the supplied inline shell action; no server configuration was changed. Moving Jenkins to execute this repository copy requires separately configuring repository access, the script path and `NTFY_URL`.

Validation here is syntax-only (`sh -n`), not execution. Next capture a sanitized recent build result and verify prerequisites and failure/recovery cases on an agreed safe target. Installation, backup and restore guidance remains in the [Jenkins service runbook](../../../services/jenkins/README.md).
