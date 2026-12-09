#!/bin/dash
: "${USER:=$(id -un)}"
: "${HOME:=$(getent passwd "$USER" | cut -d: -f6)}"
: "${UID:=$(getent passwd "$USER" | cut -d: -f3)}"
: "${GID:=$(getent passwd "$USER" | cut -d: -f4)}"
: "${GROUP:=$(getent group "${GID}" | cut -d: -f1)}"
: "${GIT_CONFIG_DIR:=${HOME}/.config/git}"

# 2. Set if not set
export USER HOME UID GID GROUP GIT_CONFIG_DIR

## Error/Status Messages
message() { (
RED='\033[0;31m'
GREEN='\033[0;32m'
ORANGE='\033[0;33m' 
CYAN='\033[0;36m' 
CLR='\033[0m'
# shellcheck disable=SC2124
COLOR="${1}";  [ $# -gt 0 ] && shift; MESSAGE="${@}"
   case ${COLOR} in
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
ensure_agent_dir() { (set -eu; if [ ! -d /run/user/"${UID}"/git_agent ]; then sudo mkdir -p /run/user/"${UID}"/git_agent && sudo chown -R "${USER}":"${GROUP}" /run/user/"${UID}"/git_agent ; fi; ); }
check_ssh_sk_helper() { (set -eu; if ldd "${SSH_SK_HELPER}" | grep libfido2 >/dev/null 2>&1; then return 0; else err 'Provided SSH_SK_HELPER: '"${SSH_SK_HELPER}"' Does not support libfido2'; return 1; fi; ); }




get_first_bin() {
    missing=0
for ITEM in "$@"; do 
           if [ -x "/bin/${ITEM}" ] || [ -x "/usr/bin/${ITEM}" ];
              then break
         elif [ -x "/lib/${ITEM}" ] || [ -x "/usr/lib/${ITEM}" ]; 
              then break
         elif [ -x "/lib/openssh/${ITEM}" ] || [ -x "/usr/lib/openssh/${ITEM}" ];
              then if [ "${ITEM}" == "ssh-sk-helper" ];
                   then if [ -x "/lib/openssh/${ITEM}" ]; then export SSH_SK_HELPER="/lib/openssh/${ITEM}"; 
                      elif [ -x "/usr/lib/openssh/${ITEM}" ]; then export SSH_SK_HELPER="/usr/lib/openssh/${ITEM}"; 
                        fi; fi; 
         else report_missing "${ITEM}" && return 1; fi
 done
    
}

report_missing() (
case "${binary:-${1}}" in fido2-token|fido2-cred|fido2-assert) PKG='libfido2-tools' ;; rg|ripgrep) PKG='ripgrep' ;; nvim|neovim) PKG='neovim' ;; fzf) PKG='fzf' ;;  bat|batcat) PKG='bat batcat' ;; ssh-sk-helper|ssh-pkcs11-helper|ssh-keygen|ssh-keyscan|ssh-keysign|ssh|ssh-add|ssh-agent|ssh-argv0|ssh-copy-id) PKG='openssh-client' ;; esac
err 'Missing: '"${binary}"
fx 'Please Install: '"${PKG}"
info 'apt install '"${PKG}"
)


checks() {
ensure_agent_dir
1>/dev/null 2>&1 get_first_bin /bin/fido2-token /usr/bin/fido2-token || err 'Missing: fido2-token' && fx 'Please Install: fido2-tools' && info '"apt install fido2-tools"'
check_ssh_sk_helper; }

checks

  set_env() {       
         PIDFILE=/run/user/"${UID}"/git_agent/git_ssh_agent.pid
         GIT_SSH_AUTH_SOCK=/run/user/"${UID}"/git_agent/git_ssh_agent.sock
         GIT_SSH_AGENT_PID="${GIT_SSH_AGENT_PID:-}" 
         SSH_ASKPASS=''
         SSH_ASKPASS_REQUIRE=never
         DISPLAY=''
         SSH_PKCS11_PROVIDER=''
         export GIT_SSH_AUTH_SOCK SSH_ASKPASS_REQUIRE PIDFILE SSH_PKCS11_PROVIDER DISPLAY SSH_ASKPASS
        # SSH_SK_PROVIDER=''
  }

  ## Generic: Inject env into ssh-* on every call; for testing/checking states
     git_agent() { ( set -eu; set_env; SSH_AUTH_SOCK="$GIT_SSH_AUTH_SOCK" SSH_AGENT_PID="$GIT_SSH_AGENT_PID" ssh-agent "$@"; ); }
     git_add()   { ( set -eu; set_env; SSH_AUTH_SOCK="$GIT_SSH_AUTH_SOCK" SSH_AGENT_PID="$GIT_SSH_AGENT_PID" ssh-add "$@"; ); }
