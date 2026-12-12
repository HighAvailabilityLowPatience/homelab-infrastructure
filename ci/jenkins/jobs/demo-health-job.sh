#!/bin/sh

API_URL="https://demo-api.halpdemo.app"
: "${NTFY_URL:?Set NTFY_URL in Jenkins configuration}"
DEV_HOST="vireo@192.168.1.236"

# Do not enable shell tracing: credentials stay on the VM.
set +x

# Send a failure notification. Notification failure must not hide job failure.
notify_failure() {
  curl --fail --silent --show-error \
    --connect-timeout 5 \
    --max-time 15 \
    -H "Title: Demo monitoring needs attention" \
    -H "Priority: high" \
    --data-binary "$1" \
    "$NTFY_URL" >/dev/null ||
      echo "WARNING: ntfy notification could not be delivered"
}

# Required local tools.
for command in curl jq ssh mktemp; do
  if ! command -v "$command" >/dev/null 2>&1; then
    echo "Missing required command: $command"
    exit 1
  fi
done

RESPONSE_FILE=$(mktemp) || exit 1
trap 'rm -f "$RESPONSE_FILE"' EXIT HUP INT TERM

# Return codes:
#   0 = running
#   1 = confirmed non-running or explicitly missing container
#   2 = cannot determine state; do not blindly redeploy
check_status() {
  app="$1"

  code=$(curl --silent --show-error \
    --connect-timeout 5 \
    --max-time 10 \
    -o "$RESPONSE_FILE" \
    -w '%{http_code}' \
    "$API_URL/v1/apps/$app/status")

  if [ "$?" -ne 0 ]; then
    echo "$app: status request failed"
    return 2
  fi

  # Only this specific API response means the configured container is missing.
  if [ "$code" = "404" ] &&
    jq -e '.error == "Configured container does not exist"' \
      "$RESPONSE_FILE" >/dev/null 2>&1; then
    echo "$app: configured container is missing"
    return 1
  fi

  if [ "$code" != "200" ]; then
    echo "$app: status endpoint returned HTTP $code"
    return 2
  fi

  # Validate the response before trusting its state.
  if ! jq -e --arg id "$app" '
    type == "object" and
    .id == $id and
    (.running | type == "boolean") and
    (.status | type == "string")
  ' "$RESPONSE_FILE" >/dev/null 2>&1; then
    echo "$app: invalid status response"
    return 2
  fi

  if jq -e '
    .running == true and .status == "running"
  ' "$RESPONSE_FILE" >/dev/null; then
    echo "$app: running"
    return 0
  fi

  # Transitional states may mean another operation is already underway.
  if jq -e '
    .running == false and
    (.status == "exited" or
     .status == "created" or
     .status == "dead")
  ' "$RESPONSE_FILE" >/dev/null; then
    echo "$app: container is not running"
    return 1
  fi

  echo "$app: transitional or unexpected container state"
  return 2
}

# Execute recovery on the VM.
# The API token is read inside demo-api and never sent to Jenkins.
redeploy_app() {
  case "$1" in
    astro|change) ;;
    *) return 1 ;;
  esac

  ssh -o BatchMode=yes -o ConnectTimeout=10 \
    -o ServerAliveInterval=15 -o ServerAliveCountMax=3 \
    "$DEV_HOST" "docker exec -i demo-api node - '$1'" <<'NODE'
const fs = require("node:fs");
const appId = process.argv[2];

async function main() {
  const token = fs.readFileSync(
    process.env.API_TOKEN_FILE,
    "utf8"
  ).trim();

  const response = await fetch(
    `http://127.0.0.1:9000/v1/deployments/${appId}`,
    {
      method: "POST",
      headers: { Authorization: `Bearer ${token}` },
      signal: AbortSignal.timeout(180000)
    }
  );

  const result = await response.json();

  // Only selected, non-secret fields are logged.
  console.log(JSON.stringify({
    appId,
    httpStatus: response.status,
    status: result.status,
    cleanup: result.cleanup,
    recovery: result.deployment?.recovery,
    requestId: result.requestId
  }));

  if (
    !response.ok ||
    result.status !== "deployed" ||
    result.cleanup !== "complete"
  ) {
    process.exitCode = 1;
  }
}

main().catch(() => {
  console.error(
    "Deployment request failed or timed out; outcome may be uncertain"
  );
  process.exitCode = 1;
});
NODE
}

# Evaluate both before beginning recovery.
check_status astro
ASTRO_FIRST=$?

check_status change
CHANGE_FIRST=$?

if [ "$ASTRO_FIRST" -eq 0 ] && [ "$CHANGE_FIRST" -eq 0 ]; then
  echo "Both calculators are running"
  exit 0
fi

echo "Waiting five seconds to confirm..."
sleep 5

JOB_FAILED=0

for app in astro change; do
  case "$app" in
    astro) first="$ASTRO_FIRST" ;;
    change) first="$CHANGE_FIRST" ;;
  esac

  # Leave initially healthy applications alone this run.
  [ "$first" -eq 0 ] && continue

  check_status "$app"
  confirmed=$?

  if [ "$confirmed" -eq 0 ]; then
    echo "$app: recovered before intervention"
    continue
  fi

  # Require two explicit non-running observations before recovery.
  if [ "$first" -ne 1 ] || [ "$confirmed" -ne 1 ]; then
    notify_failure \
      "$app: monitoring could not confirm a stopped container. No deployment attempted. Check API, tunnel, Docker and container state."
    JOB_FAILED=1
    continue
  fi

  echo "$app: confirmed down; attempting one redeployment"

  redeploy_app "$app"
  deployment_result=$?

  restored=0
  attempt=1

  while [ "$attempt" -le 10 ]; do
    echo "$app: verification attempt $attempt"

    if check_status "$app"; then
      restored=1
      break
    fi

    [ "$attempt" -lt 10 ] && sleep 3
    attempt=$((attempt + 1))
  done

  if [ "$deployment_result" -eq 0 ] && [ "$restored" -eq 1 ]; then
    echo "$app: recovery successful and externally verified"
  else
    notify_failure \
      "$app: recovery needs attention. Deployment exit=$deployment_result; running verified=$restored. Check Jenkins logs before retrying; a timed-out deployment may still be executing."
    JOB_FAILED=1
  fi
done

exit "$JOB_FAILED"