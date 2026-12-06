#!/bin/dash
_UID_="$(id -u)"
UID="${UID:-$(id -u)}" || true
USER="${USER:-$(id -un)}"
HOME="${HOME:-/home/${USER}}"

message() { (
RED='\033[0;31m'
GREEN='\033[0;32m'
ORANGE='\033[0;33m' 
CLR='\033[0m'

cmd="${1}";  [ $# -gt 0 ] && shift; MESSAGE="${@}"
   case $cmd in
   msg) printf '%b%s%b: %s\n' "${GREEN}" '[STATUS]' "${CLR}" "${MESSAGE}" >&2;;
   err) printf '%b%s%b: %s\n' "${RED}" '[ERROR]' "${CLR}" "${MESSAGE}" >&2;;
   fx) printf '%b%s%b: %s\n' "${ORANGE}" '[FIXING]' "${CLR}" "${MESSAGE}" >&2;;
esac 
); }
err() ( message err "$@"; )
msg() ( message msg "$@"; )
fx() ( message fx "$@"; )

ensure_agent_dir() { ( if [ ! -d /run/user/"${_UID_}"/git_agent ]; then sudo mkdir -p /run/user/"${_UID_}"/git_agent && sudo chown -R /run/user/"${_UID_}"/git_agent "${USER}":"${USER}"; fi; ); }

check_ssh_sk_helper() { ( if ldd "${SSH_SK_HELPER}" | grep libfido2 2>&1 >/dev/null; then return 0; else return 1; fi; ); }

checks() {
ensure_agent_dir
check_ssh_sk_helper || printf 'Error:\n'; printf '\t%s %s %s\n' 'Provided SSH_SK_HELPER:' "${SSH_SK_HELPER}" 'Does Not support libfido2'

if [ ! -x /usr/bin/fido2-token ] && [ ! -x /bin/fido2-token ]; then 
printf 'Missing: fido2-token' >&2
printf 'Please Install:\n "apt install fido2-tools"' >&2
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
         PIDFILE=/run/user/"${_UID_}"/git_agent/git_ssh_agent.pid
         export GIT_SSH_AUTH_SOCK=/run/user/"${_UID_}"/git_agent/git_ssh_agent.sock
         SSH_ASKPASS='' SSH_ASKPASS_REQUIRE=never DISPLAY='' SSH_PKCS11_PROVIDER=''


set_git_config_dir
}; 
     git_agent() { ( set_env; SSH_AUTH_SOCK="$GIT_SSH_AUTH_SOCK" SSH_AGENT_PID="$GIT_SSH_AGENT_PID" ssh-agent "$@"; ); }
     git_add() { ( set_env; SSH_AUTH_SOCK="$GIT_SSH_AUTH_SOCK" SSH_AGENT_PID="$GIT_SSH_AGENT_PID" ssh-add "$@"; ); }
