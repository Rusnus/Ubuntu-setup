# shellcheck shell=bash

ADMIN_USER="${ADMIN_USER:-admin}"
SSH_KEY_FILE="${SSH_KEY_FILE:-}"
SSH_PORT="${SSH_PORT:-22}"
EXTRA_PORTS="${EXTRA_PORTS:-}"
SSH_ALLOW_USERS="${SSH_ALLOW_USERS:-}"
BAN_TIME="${BAN_TIME:-3600}"
FIND_TIME="${FIND_TINE:-600}"
MAX_RETRY="${MAX_RETRY:-5}"
REBOOT_IF_NEEDED="${REBOOT_IF_NEEDED:-false}"
NOTIFY_EMAIL="${NOTIFY_EMAIL:-}"

validate_config() {
	if ! [[ "$SSH_PORT" =~ ^[1-9][0-9]{0,4}$ ]] || (( $SSH_PORT > 65535 )); then
		die "SSH_PORT must be a number from 1 to 65535"
	fi
	if ! [[ "$MAX_RETRY" =~ ^[1-9][0-9]{0,2}$ ]]; then
		die "MAX_RETRY must be a number from 1 to 999"
	fi

	if ! [[ "$BAN_TIME" =~ ^(-1|[1-9][0-9]{0,5}[smhdw]?)$ ]]; then
		die "invalid BAN_TIME"
	fi

	if ! [[ "$FIND_TIME" =~ ^[1-9][0-9]{0,5}[smhdw]?$ ]]; then
		die "invalid FIND_TIME"
	fi
}
