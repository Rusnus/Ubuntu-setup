#!/usr/bin/env bash

source "$(dirname "$0")/logger.sh"

set -euo pipefail

SSH_PORT="${SSH_PORT:-22}"
BAN_TIME="${BAN_TIME:-3600}"
FIND_TIME="${FIND_TIME:-600}"
MAX_RETRY="${MAX_RETRY:-5}"

install_fail2ban() {
	if ! apt-get install -y fail2ban >> "$LOG_FILE" 2>&1; then
		log "ERROR: failed to install fail2ban, see $LOG_FILE"
		return 1
	fi
	log "fail2ban installed"
}

configure_fail2ban() {
	cat > /etc/fail2ban/jail.local <<EOF

[DEFAULT]
bantime = ${BAN_TIME}
findtime = ${FIND_TIME}
maxretry = ${MAX_RETRY}
backend = systemd
banaction = ufw

[sshd]
enabled = true
port 	= ${SSH_PORT}
EOF
	log "jail.local written (bantime=${BAN_TIME})"
}

enable_fail2ban() {
 if ! systemctl enable fail2ban >> "$LOG_FILE" 2>&1; then
  log "ERROR: failed to enable fail2ban, see $LOG_FILE"
  return 1
 fi
 if ! systemctl restart fail2ban >> "$LOG_FILE" 2>&1; then
  log "ERROR: failed to restart fail2ban, see $LOG_FILE"
  return 1
 fi

	sleep 2
	fail2ban-client status sshd >> "$LOG_FILE" 2>&1 || log "fail2ban sshd jail not yet active"
}

main() {
	log "=== Module: fail2ban ==="
	install_fail2ban
	configure_fail2ban
	enable_fail2ban
	log "fail2ban configured"
}

main "$@"

