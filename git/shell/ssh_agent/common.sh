#!/bin/dash
_UID_="$(id -u)"
UID="${UID:-$(id -u)}" || true
USER="${USER:-$(id -un)}"
HOME="${HOME:-/home/${USER}}"

[ ! -d /run/user/"${_UID_}"/git_agent ] && sudo mkdir -p /run/user/"${_UID_}"/git_agent


  set_env() {         
         PIDFILE=/run/user/"${_UID_}"/git_agent/git_ssh_agent.pid
         export GIT_SSH_AUTH_SOCK=/run/user/"${_UID_}"/git_agent/git_ssh_agent.sock
         SSH_ASKPASS='' SSH_ASKPASS_REQUIRE=never DISPLAY='' SSH_PKCS11_PROVIDER=''


         for SK_HELPER in /lib/openssh/ssh-sk-helper /usr/lib/openssh/ssh-sk-helper; do
    if [ -x "${SK_HELPER}" ]; then
        export SSH_SK_HELPER="$helper"
        break
    fi
done

if ldd "${SSH_SK_HELPER}" | grep libfido2 2>&1 >/dev/null; then 
return 0; else printf 'Error:\n'; printf '\t%s %s %s\n' 'Provided SSH_SK_HELPER:' "${SSH_SK_HELPER}" 'Does Not support libfido2'; fi

         
[ -d "${HOME}/.config/git" ] && GIT_CONFIG_DIR="${HOME}/.config/git"
[ -d "${HOME}/.config/git/git" ] && GIT_CONFIG_DIR="${HOME}/.config/git/git"
export GIT_CONFIG_DIR
}; 
     git_agent() { ( set_env; SSH_AUTH_SOCK="$GIT_SSH_AUTH_SOCK" SSH_AGENT_PID="$GIT_SSH_AGENT_PID" ssh-agent "$@"; ); }
     git_add() { ( set_env; SSH_AUTH_SOCK="$GIT_SSH_AUTH_SOCK" SSH_AGENT_PID="$GIT_SSH_AGENT_PID" ssh-add "$@"; ); }
