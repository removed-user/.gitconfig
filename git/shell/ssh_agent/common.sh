#!/bin/dash
: "${USER:=$(id -un)}"
: "${HOME:=$(getent passwd "$USER" | cut -d: -f6)}"
: "${UID:=$(getent passwd "$USER" | cut -d: -f3)}"
: "${GID:=$(getent passwd "$USER" | cut -d: -f4)}"
: "${GROUP:=$(getent group "${GID}" | cut -d: -f1)}"
: "${GIT_CONFIG_DIR:=${HOME}/.config/git}"

# Set "proxy" vars  
SSH_ASKPATH="$(git config get data.paths.askpass 2>/dev/null || true)"
REQUIRE_SSH_ASKPASS=force

SSH_ASKPASS="${SSH_ASKPATH}"
SSH_ASKPASS_REQUIRE="${REQUIRE_SSH_ASKPASS}"
# prefer: Uses SSH_ASKPASS if DISPLAY is set
# force: Always uses SSH_ASKPASS
# never: Never uses SSH_ASKPASS

# 2. Set if not set
export USER HOME UID GID GROUP GIT_CONFIG_DIR SSH_ASKPASS SSH_ASKPASS_REQUIRE 

## Error/Status Messages
message() { (
RED='\033[0;31m'
GREEN='\033[0;32m'
ORANGE='\033[0;33m' 
CYAN='\033[0;36m' 
CLR='\033[0m'

case "${INTERACTIVE:-y}" in 
y) OUTPUT='>&2' ;;
n) OUTPUT='> logs/ssh_errors.log' ;;
esac

# shellcheck disable=SC2124
COLOR="${1}";  [ $# -gt 0 ] && shift; MESSAGE="${@}"
   case ${COLOR} in
    GREEN) eval "printf '%b%-8s%b: %s\n' '"${GREEN}"'  '[STATUS]' '"${CLR}"' '"${MESSAGE}"' "${OUTPUT}"";;
      RED) eval "printf '%b%-8s%b: %s\n' '"${RED}"'    '[ERROR]'  '"${CLR}"' '"${MESSAGE}"' "${OUTPUT}"";;
   ORANGE) eval "printf '%b%-8s%b: %s\n' '"${ORANGE}"' '[FIXING]' '"${CLR}"' '"${MESSAGE}"' "${OUTPUT}"";;
     CYAN) eval "printf '%b%-8s%b: %s\n' '"${CYAN}"'   '[INFO]'   '"${CLR}"' '"${MESSAGE}"' "${OUTPUT}"";;
esac 
); }
msg() ( message GREEN "$@"; )
err() ( message RED "$@"; )
fx() ( message ORANGE "$@"; )
info() ( message CYAN "$@"; )

## Common checks 
ensure_agent_dir() { (set -eu; if [ ! -d /run/user/"${UID}"/git_agent ]; then sudo mkdir -p /run/user/"${UID}"/git_agent && sudo chown -R "${USER}":"${GROUP}" /run/user/"${UID}"/git_agent ; fi; ); }
check_ssh_sk_helper() { (set -eu; if ldd "${SSH_SK_HELPER}" | grep libfido2 >/dev/null 2>&1; then return 0; else err 'Provided SSH_SK_HELPER: '"${SSH_SK_HELPER}"' Does not support libfido2'; return 1; fi; ); }

item_exists() {
report_missing() ( binary=${1}; case "${binary}" in fido2-token|fido2-cred|fido2-assert) PKG='libfido2-tools' ;; xxd) PKG=xxd ;; rg|ripgrep) PKG='ripgrep' ;; nvim|neovim) PKG='neovim' ;; fzf) PKG='fzf' ;;  bat|batcat) PKG='bat batcat' ;; ssh-sk-helper|ssh-pkcs11-helper|ssh-keygen|ssh-keyscan|ssh-keysign|ssh|ssh-add|ssh-agent|ssh-argv0|ssh-copy-id) PKG='openssh-client' ;; esac ; err 'Missing: '"${binary}"; fx 'Please Install: '"${PKG}"; info 'apt install '"${PKG}" )
for ITEM in "$@"; do 
           if [ -x "/bin/${ITEM}" ] || [ -x "/usr/bin/${ITEM}" ];
              then continue
         elif [ -x "/lib/${ITEM}" ] || [ -x "/usr/lib/${ITEM}" ]; 
              then continue
         elif [ -x "/lib/openssh/${ITEM}" ] || [ -x "/usr/lib/openssh/${ITEM}" ];
              then if [ "${ITEM}" = "ssh-sk-helper" ];
                   then if [ -x "/lib/openssh/${ITEM}" ]; then export SSH_SK_HELPER="/lib/openssh/${ITEM}"; continue
                      elif [ -x "/usr/lib/openssh/${ITEM}" ]; then export SSH_SK_HELPER="/usr/lib/openssh/${ITEM}"; 
                        fi; fi; 
         else report_missing "${ITEM}"; fi
 done    
}

item_exists fido2-token ssh-sk-helper nvim rg fzf xxd
ensure_agent_dir
check_ssh_sk_helper



  _git_ssh_env() {
         : "${USER:=$(id -un)}"
         : "${HOME:=$(getent passwd "$USER" | cut -d: -f6)}"
         : "${UID:=$(getent passwd "$USER" | cut -d: -f3)}"
         : "${GID:=$(getent passwd "$USER" | cut -d: -f4)}"
         : "${GROUP:=$(getent group "${GID}" | cut -d: -f1)}"
         : "${GIT_CONFIG_DIR:=${HOME}/.config/git}"
         # Set "proxy" vars  
         SSH_ASKPATH="$(realpath $(git config get data.paths.askpass 2>/dev/null || true))"
         REQUIRE_SSH_ASKPASS=force

         RUN_ASKPASS=y
         PIDFILE=/run/user/"${UID}"/git_agent/git_ssh_agent.pid
         GIT_SSH_AUTH_SOCK=/run/user/"${UID}"/git_agent/git_ssh_agent.sock
         GIT_SSH_AGENT_PID="${GIT_SSH_AGENT_PID:-}" 
         SSH_ASKPASS="${SSH_ASKPATH}"
         SSH_ASKPASS_REQUIRE="${REQUIRE_SSH_ASKPASS:=force}"
         DISPLAY=''
         SSH_PKCS11_PROVIDER=''
         export GIT_SSH_AUTH_SOCK PIDFILE SSH_PKCS11_PROVIDER DISPLAY SSH_ASKPASS SSH_ASKPASS_REQUIRE RUN_ASKPASS
        # SSH_SK_PROVIDER=''
  }

  ## Generic: Inject env into ssh-* on every call; for testing/checking states
     _git_agent() { ( set -eu; _git_ssh_env; SSH_AUTH_SOCK="$GIT_SSH_AUTH_SOCK" SSH_AGENT_PID="$GIT_SSH_AGENT_PID" ssh-agent "$@"; ); }
     _git_add()   { ( set -eu; _git_ssh_env; SSH_AUTH_SOCK="$GIT_SSH_AUTH_SOCK" SSH_AGENT_PID="$GIT_SSH_AGENT_PID" ssh-add "$@"; ); }
