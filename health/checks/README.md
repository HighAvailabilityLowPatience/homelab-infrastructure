# Read-only SSH health checks

Planned contract: identify target using VMID/IP/MAC inventory, verify SSH host keys, use a least-privilege account and finite connection/command timeouts. Check an explicit service/container state and application readiness endpoint when available. Report timestamp, target, check, result and concise sanitized evidence.

Distinguish application-unhealthy from SSH/network failure and unknown results. Unreachable hosts do not authorize redeployment. Select commands only after actual service owners and endpoints are confirmed. This folder contains no active checks.
