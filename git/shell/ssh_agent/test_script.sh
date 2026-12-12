#!/bin/dash
: "${USER:=$(id -un)}"
: "${HOME:=$(getent passwd "$USER" | cut -d: -f6)}"
: "${UID:=$(getent passwd "$USER" | cut -d: -f3)}"
: "${GID:=$(getent passwd "$USER" | cut -d: -f4)}"
: "${GROUP:=$(getent group "${GID}" | cut -d: -f1)}"
: "${GIT_CONFIG_DIR:=${HOME}/.config/git}"
get_agent_dir() ( DASH_SOURCE=$(realpath -- "$0" 2>/dev/null || readlink -f -- "$0"); git -C "$(dirname -- "$DASH_SOURCE")" rev-parse --show-prefix | sed 's|/$||; /^$/s|^|.|' )
AGENT_PREFIX_DIR="${GIT_CONFIG_DIR}"/"$(get_agent_dir)"
#. "${AGENT_PREFIX_DIR}/common.sh"
. "${AGENT_PREFIX_DIR}/t2.sh"
