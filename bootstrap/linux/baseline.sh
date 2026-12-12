#!/usr/bin/env bash
# Linux VM baseline. Check by default; --apply makes explicit host changes.
set -u
set -o pipefail
export LC_ALL=C
APPLY=0
MONITOR=192.168.1.237
PORT=514
ADMIN=
MIN_FREE_MB=1024
MAX_USED=90
FAILURES=0
WARNINGS=0
usage() {
  cat <<'HELP'
Usage: sudo bash baseline.sh [--apply] --admin USER [options]
  --apply                Install missing baseline packages, enable services,
                         configure TCP rsyslog forwarding and emit a test log.
  --admin USER           Existing management account to check (no user/key creation).
  --monitor HOST         Monitoring destination (default: 192.168.1.237).
  --port PORT            rsyslog TCP port (default: 514).
  --min-free-mb N        Minimum free space per local filesystem (default: 1024).
  --max-used-percent N   Maximum disk/inode use (default: 90).
  --help                 Show help; no host access.
Check mode changes no configuration and sends no test log. It does make TCP/HTTP probes.
Apply supports Debian/Ubuntu with systemd and configured APT repositories.
Exit: 0 local checks passed; 1 checks failed; 2 usage/setup/apply failure.
Remote SSH login, unique identity, log receipt and Prometheus scraping need separate verification.
HELP
}
die() { printf 'ERROR: %s\n' "$*" >&2; exit 2; }
pass() { printf 'PASS  %s\n' "$*"; }
fail() { printf 'FAIL  %s\n' "$*"; FAILURES=$((FAILURES + 1)); }
warn() { printf 'CHECK %s\n' "$*"; WARNINGS=$((WARNINGS + 1)); }
while [ "$#" -gt 0 ]; do
  case "$1" in
    --help|-h) usage; exit 0 ;;
    --apply) APPLY=1; shift ;;
    --admin|--monitor|--port|--min-free-mb|--max-used-percent)
      [ "$#" -ge 2 ] || die "Missing value for $1"
      case "$1" in
        --admin) ADMIN=$2 ;; --monitor) MONITOR=$2 ;; --port) PORT=$2 ;;
        --min-free-mb) MIN_FREE_MB=$2 ;; --max-used-percent) MAX_USED=$2 ;;
      esac
      shift 2 ;;
    *) die "Unknown argument: $1" ;;
  esac
done
[[ "$MONITOR" =~ ^[A-Za-z0-9][A-Za-z0-9.-]*$ ]] || die 'Monitor must be an IPv4 address or DNS name'
[[ "$ADMIN" =~ ^[a-zA-Z_][a-zA-Z0-9_-]*\$?$ ]] || die 'Supply an existing account with --admin USER'
for n in "$PORT" "$MIN_FREE_MB" "$MAX_USED"; do
  [[ "$n" =~ ^[1-9][0-9]{0,8}$ ]] || die 'Numeric options must be positive decimal integers'
done
(( PORT <= 65535 && MAX_USED <= 100 )) || die 'Invalid port or percentage'
[ "$(uname -s)" = Linux ] || die 'Run on a Linux VM, not a workstation running macOS/Windows'
[ "$EUID" -eq 0 ] || die 'Run with sudo for complete configuration and SSH checks'
[ -d /run/systemd/system ] || die 'This baseline requires systemd'
for cmd in systemctl timeout ip getent awk df findmnt; do
  command -v "$cmd" >/dev/null || die "Required inspection tool missing: $cmd"
done
unit() {
  local u
  for u in "$@"; do
    if [ "$(systemctl show "$u.service" -p LoadState --value 2>/dev/null)" = loaded ]; then
      printf '%s\n' "$u"; return 0
    fi
  done
  return 1
}
service_check() {
  local u=$1
  if [ -n "$u" ] && systemctl is-active --quiet "$u" && systemctl is-enabled --quiet "$u"; then
    pass "$u active and enabled at boot"
  else
    fail "${u:-Missing service} must be active and enabled at boot"
  fi
}
# Manage only this drop-in. Preserve prior forwarding rules; report them for review.
CONF=/etc/rsyslog.d/60-homelab-forwarding.conf
configure_forwarding() {
  local candidate backup=''
  candidate=$(mktemp /etc/rsyslog.d/.homelab-forwarding.XXXXXX) || die 'Cannot stage rsyslog config'
  cat > "$candidate" <<CONFIG
# Managed by homelab-infrastructure/bootstrap/linux/baseline.sh
# TCP on the trusted LAN; TLS is not configured by this baseline.
action(type="omfwd" target="$MONITOR" port="$PORT" protocol="tcp"
       action.resumeRetryCount="-1" queue.type="LinkedList" queue.size="10000")
CONFIG
  chmod 644 "$candidate"
  if [ -L "$CONF" ]; then rm -f "$candidate"; die 'Refusing to replace symlink at managed config'; fi
  if cmp -s "$candidate" "$CONF"; then rm -f "$candidate"; return; fi
  if [ -e "$CONF" ]; then
    backup=$(mktemp /etc/rsyslog.d/.homelab-previous.XXXXXX) || die 'Cannot preserve previous config'
    cp -p "$CONF" "$backup" || die 'Cannot copy previous config'
  fi
  mv "$candidate" "$CONF" || die 'Cannot install forwarding config'
  if ! rsyslogd -N1; then
    if [ -n "$backup" ]; then mv "$backup" "$CONF"; else rm -f "$CONF"; fi
    die 'rsyslog validation failed; previous managed config restored; service not restarted'
  fi
  if ! systemctl restart rsyslog; then
    if [ -n "$backup" ]; then mv "$backup" "$CONF"; else rm -f "$CONF"; fi
    systemctl restart rsyslog || true
    die 'rsyslog restart failed; previous managed config restored; inspect service'
  fi
  [ -z "$backup" ] || rm -f "$backup"
}
SELF_MONITOR=0
MONITOR_IPS=$(getent ahostsv4 "$MONITOR" | awk '{print $1}' | sort -u)
for local_ip in $(ip -o -4 address show | awk '{split($4,a,"/"); print a[1]}'); do
  if printf '%s\n' "$MONITOR_IPS" | grep -Fxq "$local_ip"; then SELF_MONITOR=1; fi
done
SSH_UNIT=$(unit ssh sshd || true)
EXPORTER=$(unit prometheus-node-exporter node_exporter || true)
TIME_UNIT=$(unit chrony chronyd systemd-timesyncd ntpsec ntp || true)
if [ "$APPLY" -eq 1 ]; then
  [ -r /etc/os-release ] || die 'Cannot identify distribution'
  . /etc/os-release
  case "${ID:-}" in ubuntu|debian) ;; *) die 'Apply currently supports Debian/Ubuntu only; no changes made' ;; esac
  command -v apt-get >/dev/null || die 'APT is required for apply'
  packages=(openssh-server rsyslog curl ca-certificates iproute2 coreutils util-linux)
  [ -n "$EXPORTER" ] || packages+=(prometheus-node-exporter)
  [ -n "$TIME_UNIT" ] || packages+=(chrony)
  # Existing SSH configuration is preserved. Packages are installed only if absent.
  missing=()
  for pkg in "${packages[@]}"; do
    [ "$(dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null)" = 'install ok installed' ] || missing+=("$pkg")
  done
  if [ "${#missing[@]}" -gt 0 ]; then
    apt-get update || die 'APT index update failed'
    DEBIAN_FRONTEND=noninteractive apt-get -o Dpkg::Options::=--force-confold install -y "${missing[@]}" || die 'Package installation failed; review partial changes'
  fi
  SSH_UNIT=$(unit ssh sshd || true)
  EXPORTER=$(unit prometheus-node-exporter node_exporter || true)
  TIME_UNIT=$(unit chrony chronyd systemd-timesyncd ntpsec ntp || true)
  /usr/sbin/sshd -t || die 'Invalid existing SSH config; not restarting or rewriting it'
  [ -n "$SSH_UNIT" ] && systemctl enable --now "$SSH_UNIT" || die 'Cannot enable SSH'
  if [ "$SELF_MONITOR" -eq 0 ]; then configure_forwarding; fi
  systemctl enable --now rsyslog || die 'Cannot enable rsyslog'
  [ -n "$EXPORTER" ] && systemctl enable --now "$EXPORTER" || die 'Cannot enable Node Exporter'
  [ -n "$TIME_UNIT" ] && systemctl enable --now "$TIME_UNIT" || die 'Cannot enable time synchronization'
fi
printf '\nLinux baseline — %s — %s\n' "$(hostname)" "$(date -u +%FT%TZ)"
printf 'Mode: %s; log target: %s:%s/TCP\n\n' "$APPLY" "$MONITOR" "$PORT"
HOST=$(hostname)
if [ -n "$HOST" ] && [ "$HOST" != localhost ]; then pass "Hostname: $HOST"; else fail 'Set a meaningful unique hostname'; fi
MID=$(cat /etc/machine-id 2>/dev/null || true)
if [[ "$MID" =~ ^[a-f0-9]{32}$ ]] && [[ "$MID" != 00000000000000000000000000000000 ]]; then
  pass "Machine ID: $MID"
else fail 'Missing or invalid machine ID'; fi
warn 'Compare hostname/machine ID with inventory; local inspection cannot establish uniqueness'
if ip -4 route show default | awk 'END {exit NR == 0}'; then pass 'IPv4 default route present'; else fail 'No IPv4 default route'; fi
ip -o -4 address show scope global
if getent ahostsv4 "$MONITOR" >/dev/null; then pass "Monitoring destination resolves: $MONITOR"; else fail 'Monitoring destination resolution failed'; fi
# Also require an actual DNS lookup even when the monitoring destination is an IP.
if getent ahostsv4 example.com >/dev/null; then pass 'DNS lookup succeeded'; else fail 'DNS lookup failed (example.com)'; fi
if timeout 5 bash -c 'exec 3<>/dev/tcp/"$1"/"$2"' bash "$MONITOR" "$PORT" 2>/dev/null; then
  pass 'Monitoring TCP log listener reachable'
else fail 'Cannot reach monitoring TCP log listener'; fi
service_check "$SSH_UNIT"
if /usr/sbin/sshd -t; then pass 'SSH configuration syntax'; else fail 'SSH configuration invalid'; fi
if getent passwd "$ADMIN" >/dev/null; then
  ACCOUNT_HOME=$(getent passwd "$ADMIN" | cut -d: -f6)
  if [ -s "$ACCOUNT_HOME/.ssh/authorized_keys" ]; then pass "$ADMIN has a nonempty default authorized_keys file";
  else fail "$ADMIN missing default authorized_keys; review alternate AuthorizedKeysFile/Command if intentional"; fi
else fail "Management account $ADMIN does not exist"; fi
warn 'Verify a new SSH login from your management computer; keys/firewall/effective SSH policy are not changed'
service_check rsyslog
if command -v rsyslogd >/dev/null && rsyslogd -N1 >/dev/null 2>&1; then pass 'rsyslog configuration syntax'; else fail 'rsyslog missing or invalid configuration'; fi
if [ "$SELF_MONITOR" -eq 1 ]; then
  pass 'This is the monitoring receiver; client forwarding to itself is skipped'
  if [ -f "$CONF" ]; then fail 'Managed client forwarding exists on receiver; review/remove self-forwarding to prevent loops'; fi
elif [ -f "$CONF" ] && grep -Fq "target=\"$MONITOR\" port=\"$PORT\" protocol=\"tcp\"" "$CONF"; then
  pass 'Managed TCP forwarding destination configured'
else fail 'Managed forwarding config absent/different; review existing forwarding before --apply'; fi
warn 'Review other rsyslog rules for duplicate forwarding; existing rules are not removed'
if [ "$APPLY" -eq 1 ]; then
  MARKER="homelab-baseline-$(hostname)-$(date -u +%Y%m%dT%H%M%SZ)-$$"
  if logger -t homelab-baseline "$MARKER"; then warn "Confirm receipt on monitoring server: $MARKER"; else fail 'Could not emit test log'; fi
else warn 'Log delivery not tested in check mode; --apply emits a marker for receiver-side confirmation'; fi
service_check "$EXPORTER"
if command -v curl >/dev/null && curl --noproxy '*' -fsS --connect-timeout 2 --max-time 5 http://127.0.0.1:9100/metrics | grep '^node_exporter_build_info' >/dev/null; then
  pass 'Node Exporter serves metrics on local port 9100'
else fail 'Node Exporter metrics not available at local port 9100'; fi
warn 'Confirm Prometheus scrape from monitoring VM; firewall rules/scrape targets are not changed'
service_check "$TIME_UNIT"
if [ "$(timedatectl show -p NTPSynchronized --value 2>/dev/null)" = yes ]; then pass 'Clock synchronized'; else fail 'Clock not yet synchronized; inspect time service and retry'; fi
# All mounted local device-backed filesystems, including a separate Jenkins/data mount.
MOUNT_TABLE=$(findmnt -rn -o SOURCE,TARGET --real) || die 'Cannot enumerate filesystems'
MOUNTS=$(printf '%s\n' "$MOUNT_TABLE" | awk '$1 ~ /^\/dev\// {print $2}')
# Always check root, including overlay-backed environments.
while read -r mountpoint; do
  read -r free used < <(df -Pm -- "$mountpoint" | awk 'END {gsub(/%/,"",$5); print $4,$5}')
  inode_used=$(df -Pi -- "$mountpoint" | awk 'END {gsub(/%/,"",$5); print $5}')
  if [[ "$free" =~ ^[0-9]+$ && "$used" =~ ^[0-9]+$ ]] && (( free >= MIN_FREE_MB && used <= MAX_USED )); then pass "Disk $mountpoint: ${free}MiB free, ${used}% used"; else fail "Disk $mountpoint below space threshold"; fi
  if [[ "$inode_used" =~ ^[0-9]+$ ]] && (( inode_used <= MAX_USED )); then pass "Inodes $mountpoint: ${inode_used}% used"; else fail "Inode usage unavailable/high: $mountpoint"; fi
done < <(printf '/\n%s\n' "$MOUNTS" | awk 'NF && !seen[$0]++')
FAILED=$(systemctl --failed --no-legend --plain --no-pager 2>/dev/null) || fail 'Could not list failed services'
if [ -n "$FAILED" ]; then fail 'Failed systemd units require review'; printf '%s\n' "$FAILED"; else pass 'No failed systemd units'; fi
printf '\nResult: %s failed local checks; %s follow-up checks.\n' "$FAILURES" "$WARNINGS"
if [ "$FAILURES" -gt 0 ]; then printf 'NOT READY: resolve FAIL entries and rerun.\n'; exit 1; fi
printf 'LOCAL BASELINE PASSED: confirm remote SSH, log receipt, metrics scrape and unique identity before marking VM ready.\n'
