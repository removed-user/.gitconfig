#!/bin/dash
: "${USER:=$(id -un)}"
: "${HOME:=$(getent passwd "$USER" | cut -d: -f6)}"
: "${UID:=$(getent passwd "$USER" | cut -d: -f3)}"
: "${GID:=$(getent passwd "$USER" | cut -d: -f4)}"
: "${GROUP:=$(getent group "${GID}" | cut -d: -f1)}"
: "${GIT_CONFIG_DIR:=${HOME}/.config/git}"
main() (
get_agent_dir() ( DASH_SOURCE=$(realpath -- "$0" 2>/dev/null || readlink -f -- "$0"); git -C "$(dirname -- "$DASH_SOURCE")" rev-parse --show-prefix | sed 's|/$||; /^$/s|^|.|' )
AGENT_PREFIX_DIR="${GIT_CONFIG_DIR}"/"$(get_agent_dir)"
. "${AGENT_PREFIX_DIR}/common.sh"


maybe_print_startup_info() { (
    caller_name=$(ps -p "$PPID" -o comm= 2>/dev/null)
    caller_args=$(ps -p "$PPID" -o args= 2>/dev/null)
    case "${CALLER}" in
          git) ;;
            *)
        printf '=== SSH Wrapper Startup ===\n' >&2
        printf '  Script : %s (PID: %s)\n' "${0##*/}" "$$" >&2
        printf '  Caller : %s (PPID: %s)\n' "${caller_name:-unknown}" "$PPID" >&2
        printf '  Command: %s\n' "${caller_args:-unknown}" >&2
        printf '  Args   : %s\n' "${*:-none}" >&2
        printf '===========================\n' >&2 ;;
        esac
      ); }

ensure_active_agent() {
[ -z "$GIT_SSH_AGENT_PID" ] && if [ -r "$PIDFILE" ]; then
read -r GIT_SSH_AGENT_PID < "$PIDFILE"; else 
( exec "${AGENT_PREFIX_DIR}/git_agent_runner.sh" )
fi
}

exec_ssh() { ( set_env; unset GOAL PIDFILE EXTERNAL_AUTH_SOCK EXTERNAL_AGENT_PID HAS_SOCKET HAS_PIDFILE RUNNING KEYS_LOADED VALID_PID STALE_PID ORPHAN PID_SET PID_SOURCE GOAL_REACHED attempts
  set_args; eval "set -- ${SSH_ARGS} \"\$@\""
      SSH_AGENT_PID="$GIT_SSH_AGENT_PID" SSH_AUTH_SOCK="$GIT_SSH_AUTH_SOCK" \
   exec /usr/bin/ssh "$@";
   ); }


### Hardened SSH Options for Git
#### Most should be standard ssh config; But!
##### Setting it here makes it work without a well configured host
set_args() { SSH_ARGS="";
  # Escapes any ' as '\'' and wraps the entire option in single quotes
     opt() { val=$(printf '%s' "$1" | sed "s/'/'\\\\''/g"); SSH_ARGS="${SSH_ARGS} -o '${val}'"; }
     
# Situational
## Prevents servers from silently adding/rotating keys in your `known_hosts`
opt UpdateHostKeys=no
## Prevents SSH from automatically adding unencrypted disk keys into your agent. 
opt User=git
opt BatchMode=yes
opt AddKeysToAgent=no

opt Tunnel=no
opt StdinNull=no
opt RequestTTY=no
opt ForwardX11=no
opt ForwardAgent=no

opt EscapeChar=none
opt RemoteCommand=none

opt PermitLocalCommand=no
opt ClearAllForwardings=yes
opt GSSAPIAuthentication=no
opt PasswordAuthentication=no
opt EnableEscapeCommandline=no
opt GSSAPIDelegateCredentials=no
opt KbdInteractiveAuthentication=no
opt IdentityAgent="${GIT_SSH_AUTH_SOCK}"

opt SessionType=default

opt ControlMaster=no
opt IdentityFile=none
opt ForkAfterAuthentication=no
opt HostbasedAuthentication=no
opt NoHostAuthenticationForLocalhost=no

opt ProxyJump=none
opt ProxyCommand=none

opt PKCS11Provider=none
opt KnownHostsCommand=none
opt PreferredAuthentications=publickey
opt PubkeyAuthentication=yes
opt CanonicalizeHostname=no
opt VerifyHostKeyDNS=no
opt VisualHostKey=no
opt ControlPath=none
opt ControlPersist=no

opt LocalCommand=none
opt PermitRemoteOpen=none
opt GatewayPorts=no
opt ExitOnForwardFailure=yes
opt ForwardX11Trusted=no
opt ForwardX11Timeout=1
opt XAuthLocation=none
opt NumberOfPasswordPrompts=0
opt ProxyUseFdpass=no
opt StreamLocalBindUnlink=no
# SecurityKeyProvider == SSH_SK_PROVIDER; It should always be "internal" for resident keys, for as long as ssh-sk-helper has built-in libfido support
opt SecurityKeyProvider=internal



set_host_keys() { files=""; for host in ${HOSTLIST}; do if [ -r "${HOME}/.ssh/known_hosts/known_hosts-${host}" ]; then files="${files:+${files} }${HOME}/.ssh/known_hosts/known_hosts-${host}"; fi; done; KH_FILES="${files}"; }; 
HOSTLIST="gitlab github" 
HOSTLIST="${HOSTLIST}" set_host_keys

if [ -n "${KH_FILES}" ]; then
   opt "GlobalKnownHostsFile=${KH_FILES}"
   opt "UserKnownHostsFile=${KH_FILES}"
   ## Refuses to connect to unknown or changed host keys
   opt StrictHostKeyChecking=yes
else 
   ## Fallback, allow new keys on new hosts
   opt StrictHostKeyChecking=accept-new
fi; 
}




 ## Get/Set Environment + PID
set_env
maybe_print_startup_info "$@"
ensure_active_agent

if [ $# -gt 0 ]; then 
exec_ssh "$@"
fi
)
main "$@"
