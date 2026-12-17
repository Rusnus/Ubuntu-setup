#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$0")/logger.sh"

SSH_PORT="${SSH_PORT:-22}"
BAN_TIME="${BAN_TIME:-3600}"
FIND_TIME="${FIND_TIME:-600}"
MAX_RETRY="${MAX_RETRY:-5}"

validate_vars() {
	if ! [[ "$SSH_PORT" =~ ^0*[0-9]{1,5}$ ]] || ! (( 10#$SSH_PORT >= 1 && 10#$SSH_PORT <= 65535 )); then
		die "SSH_PORT must be a number from 1 to 65535"
	fi
	SSH_PORT=$((10#$SSH_PORT))

	if ! [[ "$MAX_RETRY" =~ ^0*[0-9]+$ ]]; then
		die "MAX_RETRY must be a number"
	fi
	MAX_RETRY=$((10#$MAX_RETRY))

	if ! [[ "$BAN_TIME" =~ ^(-1|[1-9][0-9]{0-7}[smhdw]?)$ ]]; then 
		die "invalid BAN_TIME"
	fi

	if ! [[ "$FIND_TIME" =~ ^[1-9][0-9]{0-7}[smhdw]?$ ]]; then
		die "invalid FIND_TIME"
	fi

}

install_fail2ban() {
	if ! DEBIAN_FRONTEND=noninteractive apt-get install -y fail2ban python3-systemd >> "$LOG_FILE" 2>&1; then
		die "failed to install fail2ban, see $LOG_FILE"
	fi
	log "fail2ban installed"
}

configure_fail2ban() {
	cat > /etc/fail2ban/jail.d/ubuntu-setup.local <<EOF
[DEFAULT]
bantime = ${BAN_TIME}
findtime = ${FIND_TIME}
maxretry = ${MAX_RETRY}
backend = systemd
banaction = ufw

[sshd]
enabled = true
port	= ${SSH_PORT}
EOF
	log "ubuntu-setup.local written (bantime=${BAN_TIME})"
}

enable_fail2ban() {
	if ! fail2ban-client -t >> "$LOG_FILE" 2>&1; then
		die "invalid fail2ban config, see $LOG_FILE"
	fi
	if ! systemctl enable fail2ban >> "$LOG_FILE" 2>&1; then
		die "failed to enable fail2ban, see $LOG_FILE"
	fi
	if ! systemctl restart fail2ban >> "$LOG_FILE" 2>&1; then
		die "failed to restart fail2ban, see $LOG_FILE"
	fi

	for _ in {1..10}; do
		if fail2ban-client status sshd >> "$LOG_FILE" 2>&1; then
			return 0
		fi
		sleep 1
	done
	die "fail2ban sshd jail not yet active after 10 attempts"
}

main() {
	validate_vars
	install_fail2ban
	configure_fail2ban
	enable_fail2ban
	log "fail2ban configured"
}

main "$@"
