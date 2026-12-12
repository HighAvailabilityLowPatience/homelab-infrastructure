# Jenkins service runbook

Jenkins runs directly on VM104's OS and coordinates SSH service checks on the development VM and redeployment through Demo API (identified by the December 12 supplied script). It is not a Docker workload. Pipeline design belongs in [ci/jenkins](../../ci/jenkins/README.md); intended limits belong in [bounded remediation](../../health/remediation/README.md).

## Fresh Jenkins VM after the baseline

The supplied [bootstrap-jenkins.sh](bootstrap-jenkins.sh) installs Jenkins on a **fresh Ubuntu 24.04 VM**, after the [Linux baseline](../../bootstrap/linux/README.md). It refuses an installed Jenkins package, an existing home `config.xml`, or a custom top-level Jenkins systemd unit. It is not an upgrade or restore script; do not run it over the current Jenkins VM.

From this directory on the fresh VM:

```sh
sudo bash bootstrap-jenkins.sh
```

The script installs Java21 first, adds the signed official Jenkins LTS APT repository, installs the available LTS package, sets home `/var/lib/jenkins` and port8080 in a systemd drop-in, enables boot startup, and waits for the login page to return HTTP200. The package creates the Jenkins user and service. It does not print the unlock password; it prints the command to read it privately.

Then open `http://<VM-IP>:8080` from your management computer and finish the setup wizard. Review firewall access separately. Create/configure [demo-health-job](../../ci/jenkins/README.md), its required tools (`curl`, `jq`, `ssh`, `mktemp`), SSH credentials/host keys and `NTFY_URL` separately; this installer creates no jobs, plugins, credentials or restored data. Baseline SSH access for your administrator does not give the Jenkins service account remote access.

An optional `JENKINS_VERSION` environment variable selects an available APT package version. Check that release's Java requirements first: the script always installs Java21, so an older selected release may be incompatible. The default LTS package is not pinned and may change between installations. The Java17 observation below describes the old server, not this fresh installation.

Saved December 12, 2026, byte-for-byte from the supplied script. Bash syntax, content/secret-pattern checks and documentation links were checked; installation, login, reboot and builds have not been tested here. A failed install may leave packages, the repository or drop-in behind; review partial state before retrying. No whole-install rollback is provided.

## Inspection record — December 9, 2026

The supplied inspection notes report the following. These were not rechecked when this runbook was saved on December 12.

| Item | Reported observation |
| --- | --- |
| Service / startup | `jenkins.service`, enabled under `multi-user.target`; boot startup link present |
| Process | `/usr/bin/jenkins`, running as user `jenkins` |
| Persistent home | `JENKINS_HOME=/var/lib/jenkins` |
| Listener | Port `8080`; [recorded server URL](http://192.168.1.241:8080/) |
| Runtime | Java 17 observed; exact Jenkins version and original package source unverified |
| Restart policy | `Restart=on-failure`, subject to systemd service start limits |
| Ordering | `Requires=network.target`, `After=network.target`; no working DNS/internet guarantee |
| Health | Active service/PID, HTTP login response, startup readiness message and listener checks passed |
| Builds / jobs | Successful build execution not established. Anonymous jobs API returned 403, requiring authentication. No job name/configuration was supplied. |

The notes contain the unfinished sentence “One configured job was found:” but no identity or configuration follows it. Do not treat this as a captured job inventory or verified job count. An anonymous API 403 is not evidence that Jenkins is unhealthy.

## Installation and configuration

Original installation, package repository and installed Jenkins version must be identified before a rebuild or upgrade. Read-only inspection examples, run on the Jenkins host:

```sh
dpkg-query -W jenkins
apt-cache policy jenkins
systemctl cat jenkins
java -version
```

Keep resulting raw configuration and logs outside Git; review them for credentials before sharing. Use systemd drop-ins through `sudo systemctl edit jenkins` for deliberate local configuration changes rather than editing the vendor unit. Recorded home and port are `/var/lib/jenkins` and `8080`; capture the actual override before recreating it.

For a replacement host, choose a Jenkins release, configure its official package repository, and select Java supported by that exact release. Java 17 is a historical runtime observation, not a current installation recommendation. The [official Linux installation guide](https://www.jenkins.io/doc/book/installing/linux/) and [Java support policy](https://www.jenkins.io/doc/book/platform-information/support-policy-java/) were reviewed December 12, 2026; check them again for the selected release. The fresh-install script above uses the official LTS repository; it does not establish the existing server's original package/release provenance. A fresh installation uses the setup wizard; recovery restores existing state before first startup.

## Startup and dependencies

Read-only inspection:

```sh
systemctl is-enabled jenkins
systemctl show jenkins -p ExecStart -p User -p WantedBy -p Restart
systemctl show jenkins -p Requires -p Wants -p Requisite -p BindsTo -p After
ls -l /etc/systemd/system/multi-user.target.wants/jenkins.service
command -v java
ls -ld /var/lib/jenkins /var/lib/jenkins/jobs
```

Jenkins needs compatible Java, writable home, sufficient disk/inodes, and an available port. No Docker or separate database dependency was declared in the inspected service; individual jobs may still require tools, credentials, agents and remote services. The recorded `network.target` ordering does not establish remote readiness.

After an approved service configuration change, reload systemd and start/enable the service as appropriate. Verify startup after a reboot by comparing its startup timestamp with that boot. No startup configuration was changed during the supplied inspection or this documentation work.

## Health and diagnosis

These examples run on the Jenkins host and do not change service state:

```sh
systemctl is-active jenkins
systemctl show jenkins -p MainPID -p ActiveEnterTimestamp
curl -sS --max-time 10 -o /dev/null -w 'HTTP status: %{http_code}\n' http://127.0.0.1:8080/login
journalctl -b -u jenkins --no-pager | grep -E 'Started jenkins|Jenkins is fully up and running'
ss -ltn | grep -E ':8080[[:space:]]'
```

Reported December 9 expectations were met: active service, nonzero PID, HTTP 200, readiness message and listener. Recheck all layers after maintenance. Separately authenticate, review a recent successful build and console output, and run an agreed safe validation job. HTTP readiness does not prove jobs, SSH access or deployment API calls work.

For failures, inspect `systemctl status jenkins --no-pager -l`, `journalctl -b -u jenkins --no-pager -n 100`, `df -h /var/lib/jenkins`, `df -i /var/lib/jenkins`, Java and port availability. Keep raw logs protected. Correct the cause before considering `sudo systemctl reset-failed jenkins` and `sudo systemctl start jenkins`; avoid restart loops.

Use an operator-configured SSH alias rather than embedding a workstation key path:

```sh
ssh -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=yes health_server
```

`health_server` is a local SSH configuration alias, not a repository-defined hostname. Configure the correct VM identity, account, key and verified host key locally. Never commit private keys or personal SSH configuration.

## Persistent data and backup — proposed, untested

`/var/lib/jenkins` contains configuration, jobs, plugins, build records and sensitive credential/encryption material. External artifacts, agent data and job-specific paths may require separate coverage. No backup coverage or successful restore is established.

Manual maintenance checklist:

1. Confirm home path, package/core/plugin versions, Java, systemd overrides, external data, ownership/UID/GID, backup destination capacity and recovery objectives. Arrange a maintenance window.
2. Use “Prepare for Shutdown” to prevent new builds, let running work finish, and stop Jenkins. Confirm it is stopped before taking a consistent backup.
3. Create a root-restricted staging directory on a verified filesystem outside Jenkins home, for example under `/var/backups/jenkins/`. Back up home with ownership, permissions, ACLs and extended attributes preserved. Include protected copies of the service/drop-ins and a version manifest. A full-home archive includes secrets; treat it accordingly.
4. Plan controller-key recovery using the [official backup guidance](https://www.jenkins.io/doc/book/system-administration/backing-up/), including separately protected key custody. Neither home archives nor controller keys belong in Git.
5. Check command exit status, archive integrity and contents; record checksums privately. Transfer backups through an approved encrypted method to protected storage **outside the VM**, verify the received copy and restrict access. Local staging alone is not disaster recovery.
6. Restart Jenkins after a successful backup, or stop and diagnose backup failure. Verify service/HTTP/readiness and a safe build. Define retention and cleanup only after off-VM verification.

This is a procedure to review and rehearse, not an executed or proven backup. Store all archives, keys, raw job exports, logs and credentials only in protected storage outside Git.

## Updates — proposed, untested

Confirm APT actually owns Jenkins before using APT. Identify the current and target release, read applicable [LTS upgrade guides](https://www.jenkins.io/doc/upgrade-guide/), check Java/agent/plugin compatibility, and complete a verified stopped backup first. Inspect `apt-cache policy jenkins` and simulate the package upgrade with `apt-get -s install --only-upgrade jenkins`; review the proposed version and changes before maintenance.

During the agreed window, drain builds, stop Jenkins, perform the reviewed package upgrade and restart. Plugin updates are deliberate changes through Manage Jenkins → Plugins, with compatible versions and a recoverable backup. Repeat service, HTTP, readiness, authenticated job and safe build checks. Validate SSH and deployment API integration only against an explicitly safe target. No upgrade was executed or validated by these notes.

## Recovery — manual and untested

1. Diagnose first. For a failed upgrade or damaged home, select an integrity-checked off-VM backup and its recorded Jenkins/core/plugin versions plus compatible Java. Reverting the package alone may not undo home/plugin migrations.
2. Prefer an isolated recovery target. Disable scheduling, agents and outbound deployment actions until deliberate validation; avoid a second controller running production jobs against the same targets.
3. Stop Jenkins and confirm it remains stopped. Verify space and exact paths. Preserve the failed home at a unique timestamped path without overwriting another copy; retain its permissions and evidence.
4. Inspect the trusted archive's layout before extraction. A backup made relative to `/var/lib` with a top-level `jenkins/` directory restores under `/var/lib`, yielding `/var/lib/jenkins`; a different layout needs different extraction paths. Reject unexpected absolute/traversal paths. Never blindly extract an unreviewed archive over live data.
5. Restore ownership, ACLs and extended attributes; match the target `jenkins` account's UID/GID or deliberately correct ownership. Restore required keys from their protected custody and systemd drop-ins from protected backup; reload systemd if changed. Confirm home, runtime and port before starting the matching Jenkins release.
6. Verify service/PID, HTTP, readiness, login, credentials availability, jobs, plugins and a safe build. Validate integrations under controlled conditions before re-enabling schedules or production redeployment. Record recovery time, data loss and rollback/cutover decisions.

No restore was tested on this VM. This service-data procedure is separate from [Proxmox VM recovery](../../recovery/proxmox/README.md).

## Job capture and remaining gaps

The December 12 user update confirms one enabled Freestyle job, `demo-health-job`, scheduled `H/2 * * * *` (every two minutes), with a shell build action, no source control, disabled concurrent builds and no post-build actions. See the [job settings](../../ci/jenkins/README.md#current-job-settings). This supplements the incomplete December 9 notes; it does not establish build success.

The [captured script and guide](../../ci/jenkins/jobs/README.md) identify Astro/change targets, Demo API endpoints, VM-local token lookup, timeouts and retry behavior. It makes one redeployment attempt per app per run; no cross-run cooldown is implemented. Verify SSH host-key policy, runtime prerequisites and last safe successful build evidence. Store raw exports and credential material outside Git.

Still missing: installed release/package source; actual configuration/drop-ins; effective job environment/SSH configuration and last successful build; deployment API implementation and locking; plugin/tool/agent inventory; off-VM backup destination/retention; tested recovery and build validation. The supplied job confirms Demo API is its deployment API; the Python integration API remains separately unidentified. A separate Health Helper process remains unverified.
