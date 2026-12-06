#!/bin/dash
DASH_SOURCE=$(realpath -- "$0" 2>/dev/null || readlink -f -- "$0")
SCRIPT_DIR=$(dirname -- "$DASH_SOURCE")
: "${USER:=$(id -un)}"
: "${HOME:=$(getent passwd "$USER" | cut -d: -f6)}"
: "${UID:=$(getent passwd "$USER" | cut -d: -f4)}"
: "${GIT_CONFIG_DIR:=${HOME}/.config/git}"

# 2. Set if unset
export USER HOME UID
check_script_dir() { (
# 3. Check if SCRIPT_DIR is at or inside "$HOME/.config/git"
TARGET_DIR=$(realpath -- "$HOME/.config/git" 2>/dev/null || readlink -f -- "$HOME/.config/git")
case "$SCRIPT_DIR/" in
    "$TARGET_DIR/"*) return 0 2>/dev/null ;; esac 
); }

## Error/Status Messages
message() { (
RED='\033[0;31m'
GREEN='\033[0;32m'
ORANGE='\033[0;33m' 
CYAN='\033[0;36m' 
CLR='\033[0m'

COLOR="${1}";  [ $# -gt 0 ] && shift; MESSAGE="${@}"
   case $COLOR in
    GREEN) printf '%b%s%b: %s\n' "${GREEN}" '[STATUS]' "${CLR}" "${MESSAGE}" >&2;;
      RED) printf '%b%s%b: %s\n' "${RED}" '[ERROR]' "${CLR}" "${MESSAGE}" >&2;;
   ORANGE) printf '%b%s%b: %s\n' "${ORANGE}" '[FIXING]' "${CLR}" "${MESSAGE}" >&2;;
     CYAN) printf '%b%s%b: %s\n' "${CYAN}" '[INFO]' "${CLR}" "${MESSAGE}" >&2;;
esac 
); }
msg() ( message GREEN "$@"; )
err() ( message RED "$@"; )
fx() ( message ORANGE "$@"; )
info() ( message CYAN "$@"; )


## Common checks 
ensure_agent_dir() { ( if [ ! -d /run/user/"${UID}"/git_agent ]; then sudo mkdir -p /run/user/"${UID}"/git_agent && sudo chown -R /run/user/"${UID}"/git_agent "${USER}":"${USER}"; fi; ); }
check_ssh_sk_helper() { ( if ldd "${SSH_SK_HELPER}" | grep libfido2 2>&1 >/dev/null; then return 0; else return 1; fi; ); }

checks() {
ensure_agent_dir
check_ssh_sk_helper || err 'Provided SSH_SK_HELPER: '"${SSH_SK_HELPER}"' Does Not support libfido2'

if [ ! -x /usr/bin/fido2-token ] && [ ! -x /bin/fido2-token ]; then 
err 'Missing: fido2-token'
fx 'Please Install: fido2-tools'
info '"apt install fido2-tools"' 
fi

for SK_HELPER in /lib/openssh/ssh-sk-helper /usr/lib/openssh/ssh-sk-helper; do
    if [ -x "${SK_HELPER}" ]; then
        export SSH_SK_HELPER="$helper"
        break
    fi
done
}

set_git_config_dir() {
[ -d "${HOME}/.config/git" ] && GIT_CONFIG_DIR="${HOME}/.config/git"
[ -d "${HOME}/.config/git/git" ] && GIT_CONFIG_DIR="${HOME}/.config/git/git"
export GIT_CONFIG_DIR
}

  set_env() {       
         PIDFILE=/run/user/"${UID}"/git_agent/git_ssh_agent.pid
         GIT_SSH_AUTH_SOCK=/run/user/"${UID}"/git_agent/git_ssh_agent.sock
         SSH_ASKPASS='' SSH_ASKPASS_REQUIRE=never DISPLAY='' SSH_PKCS11_PROVIDER=''
         export GIT_SSH_AUTH_SOCK SSH_ASKPASS_REQUIRE
set_git_config_dir
}; 
     git_agent() { ( set_env; SSH_AUTH_SOCK="$GIT_SSH_AUTH_SOCK" SSH_AGENT_PID="$GIT_SSH_AGENT_PID" ssh-agent "$@"; ); }
     git_add() { ( set_env; SSH_AUTH_SOCK="$GIT_SSH_AUTH_SOCK" SSH_AGENT_PID="$GIT_SSH_AGENT_PID" ssh-add "$@"; ); }
