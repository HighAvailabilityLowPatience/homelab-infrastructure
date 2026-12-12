#!/usr/bin/env bash
# Fresh Ubuntu 24.04 installation. Installs current Jenkins LTS by default.
# Optional: sudo env JENKINS_VERSION=<available-package-version> bash bootstrap-jenkins.sh
set -euo pipefail
[[ $EUID == 0 ]] || { echo 'Run this script with sudo.' >&2; exit 1; }
source /etc/os-release
[[ $ID == ubuntu && $VERSION_ID == 24.04 ]] || {
  echo 'This script targets Ubuntu 24.04.' >&2; exit 1;
}
if dpkg-query -W -f='${Status}' jenkins 2>/dev/null | grep -q 'install ok installed'; then
  echo 'Jenkins is already installed; refusing to change it.' >&2
  exit 1
fi
if [[ -e /var/lib/jenkins/config.xml || -e /etc/systemd/system/jenkins.service ]]; then
  echo 'An existing Jenkins configuration was found; refusing to overwrite it.' >&2
  exit 1
fi

# Install Java BEFORE Jenkins so its package service can start successfully.
apt-get update
apt-get install -y ca-certificates curl fontconfig openjdk-21-jre-headless
java_home=$(dirname "$(dirname "$(dpkg -L openjdk-21-jre-headless | awk '/\/bin\/java$/ {print; exit}')")")
[[ -x "$java_home/bin/java" ]] || { echo 'Java 21 not found.' >&2; exit 1; }
"$java_home/bin/java" -version

install -d -m 0755 /etc/apt/keyrings
curl --fail --silent --show-error --location --retry 3 \
  https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key \
  -o /etc/apt/keyrings/jenkins-keyring.asc
chmod 0644 /etc/apt/keyrings/jenkins-keyring.asc
echo 'deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/' \
  > /etc/apt/sources.list.d/jenkins.list
apt-get update

# Set the environment before the package first starts Jenkins.
install -d -m 0755 /etc/systemd/system/jenkins.service.d
cat > /etc/systemd/system/jenkins.service.d/override.conf <<EOF
[Service]
Environment="JAVA_HOME=$java_home"
Environment="JENKINS_HOME=/var/lib/jenkins"
Environment="JENKINS_PORT=8080"
Restart=on-failure
EOF
package=jenkins
if [[ -n ${JENKINS_VERSION:-} ]]; then
  package="jenkins=$JENKINS_VERSION"
fi
apt-get install -y "$package"

# The Jenkins package supplies its user, directories and systemd service.
systemctl daemon-reload
systemctl enable --now jenkins.service
systemctl is-enabled jenkins.service
systemctl is-active jenkins.service

ready=0
for attempt in {1..60}; do
  code=$(curl --silent --output /dev/null --max-time 3 \
    --write-out '%{http_code}' http://127.0.0.1:8080/login || true)
  if [[ $code == 200 ]]; then ready=1; break; fi
  sleep 2
done
if [[ $ready != 1 ]]; then
  systemctl status jenkins --no-pager -l || true
  journalctl -u jenkins -b --no-pager -n 60
  echo 'Jenkins login page did not become ready.' >&2
  exit 1
fi
dpkg-query -W jenkins
echo 'Jenkins is enabled at boot and its login page responds with HTTP 200.'
echo 'Open http://<VM-IP>:8080 and finish the initial setup wizard.'
echo 'Read the initial unlock password in your own terminal:'
echo 'sudo cat /var/lib/jenkins/secrets/initialAdminPassword'
echo 'No jobs were configured.'
