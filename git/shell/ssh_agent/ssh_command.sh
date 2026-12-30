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

   # Source common functions and set commone env
   . "${AGENT_PREFIX_DIR}/common.sh"; _git_ssh_env

maybe_print_startup_info() { 
    COMMAND_ARGS="$*"
    PARENT_COMM=$(ps -p "$PPID" -o comm= 2>/dev/null)

print_info() ( PARENT_ARGS=$(ps -p "$PPID" -o args= 2>/dev/null)
            FORMAT='  %-7s: %s\n';  set -- \
                "=== ${TITLE} ===" "" \
                "Script"  "${0##*/} (PID: $$)" \
                "Caller"  "${PARENT_COMM} (PPID: $PPID)" \
                "Command" "${PARENT_ARGS}" \
                "Args"    "${COMMAND_ARGS:-none}" \
                '===========================' ""
                 printf "${FORMAT}" "$@" )
    
case "${PARENT_COMM}" in
         git) 
         #if [ "${0##*/}" != "ssh_command.sh" ]; then TITLE='GIT STARTUP INFO'; print_info > ssh_command.log; fi
         GIT_ARGS="${COMMAND_ARGS}"
         TITLE='GIT STARTUP INFO' print_info > ssh_command.log
         ;;
           *) TITLE='UNEXPECTED CALLER' print_info 2>&1 | tee ssh_command.log; return 1
                 ;; esac
 }

#    maybe_print_startup_info() { (
#       caller_name=$(ps -p "$PPID" -o comm= 2>/dev/null)
#       caller_args=$(ps -p "$PPID" -o args= 2>/dev/null)
       ##case "${CALLER}" in
 #      case "${caller_name}" in
#           git) ;;
#             *)
#           printf '=== SSH Wrapper Startup ===\n' >&2
#           printf '  Script : %s (PID: %s)\n' "${0##*/}" "$$" >&2
#           printf '  Caller : %s (PPID: %s)\n' "${caller_name:-unknown}" "$PPID" >&2
#           printf '  Command: %s\n' "${caller_args:-unknown}" >&2
#           printf '  Args   : %s\n' "${*:-none}" >&2
#           printf '===========================\n' >&2 ;;
#        esac
#         ); }

   ensure_active_agent() {
#      [ -z "$GIT_SSH_AGENT_PID" ] && if [ -r "$PIDFILE" ]; then
#      read -r GIT_SSH_AGENT_PID < "$PIDFILE"; else 
#      ( exec "${AGENT_PREFIX_DIR}/git_agent_runner.sh" )
#      fi
######
if [ -z "$GIT_SSH_AGENT_PID" ]; then if [ ! -r "$PIDFILE" ]; then
 
err 'No Pidfile'
msg 'git key-service'
   ## start agent, async in background; disconnected from gits stdin; redirecting stdout + stderr 
   ## "${AGENT_PREFIX_DIR}/git_agent_runner.sh" </dev/null >/dev/null 2>&1 &
     ## Wait up to 2 seconds (20 x 0.1s) for socket & PIDFILE to appear
   # i=0; until { [ -S "$GIT_SSH_AUTH_SOCK" ] && [ -r "$PIDFILE" ]; } || [ "$i" -ge 20 ]; do sleep 0.1; i=$((i + 1)); done; fi
   #    read -r GIT_SSH_AGENT_PID < "$PIDFILE" || err 'Failed to read PIDFILE'; fi
######
return 1; fi; fi
   }
   
### Hardened SSH Options for Git
#### Most should be standard ssh config; But!
##### Setting it here makes it work without a well configured host
set_args() { SSH_ARGS="";
  # Escapes any ' as '\'' and wraps the entire option in single quotes
     opt() { val=$(printf '%s' "$1" | sed "s/'/'\\\\''/g"); SSH_ARGS="${SSH_ARGS} -o '${val}'"; }
     
      # Creates an array of all available "Known hosts files" 
     select_known_host_files() { files=""; for host in ${GIT_HOSTS}; do if [ -r "${HOME}/.ssh/known_hosts_dir/known_hosts-${host}" ]; then files="${files:+${files} }${HOME}/.ssh/known_hosts_dir/known_hosts-${host}"; fi; done; KH_FILES="${files}"; }; 
    # Sets `GlobalKnownHostsFile` + `UserKnownHostsFile` to that array
       ## Sets StrictHostKeyChecking to yes, or accept-new
           ## yes       : Refuses to connect to unknown or changed host keys
           ## accept-new: Allow new keys on new hosts
    set_known_host_options() { GIT_HOSTS="${GIT_HOSTS}" select_known_host_files; if [ -n "${KH_FILES}" ]; then opt "GlobalKnownHostsFile=${KH_FILES}"; opt "UserKnownHostsFile=${KH_FILES}"; opt StrictHostKeyChecking=yes; else opt StrictHostKeyChecking=accept-new; fi; };

# Why these options?
   ## UpdateHostKeys=no
   ### Prevents servers from silently adding/rotating keys in your `known_hosts`
   ## AddKeysToAgent=no
   ### Prevents SSH from automatically adding unencrypted disk keys into your agent. 
   ## SecurityKeyProvider=internal
   ### SecurityKeyProvider == SSH_SK_PROVIDER; So, It should always be "internal" for resident keys, if ssh-sk-helper has built-in libfido support


opt User=git
opt BatchMode=yes
opt UpdateHostKeys=no
opt AddKeysToAgent=no
opt Compression=yes


opt Tunnel=no
opt StdinNull=no
opt RequestTTY=no
opt ForwardX11=no
opt ForwardAgent=no

opt EscapeChar=none
opt RemoteCommand=none

opt LocalCommand=none
opt PermitLocalCommand=no
opt ClearAllForwardings=yes
opt GSSAPIAuthentication=no
opt PasswordAuthentication=no
opt EnableEscapeCommandline=no
opt GSSAPIDelegateCredentials=no
opt KbdInteractiveAuthentication=no

opt IdentityFile=none
opt IdentityAgent="${GIT_SSH_AUTH_SOCK}"

opt SessionType=default

opt ControlMaster=no
opt ControlPath=none
opt ControlPersist=no

opt ForkAfterAuthentication=no
opt HostbasedAuthentication=no
opt NoHostAuthenticationForLocalhost=no

opt ProxyJump=none
opt ProxyCommand=none

opt KnownHostsCommand=none
opt PubkeyAuthentication=yes
opt PreferredAuthentications=publickey
opt CanonicalizeHostname=no

opt VerifyHostKeyDNS=no
opt VisualHostKey=no

opt PermitRemoteOpen=none
opt GatewayPorts=no

opt ForwardX11Timeout=1
opt ForwardX11Trusted=no
opt ExitOnForwardFailure=yes

opt XAuthLocation=none
opt NumberOfPasswordPrompts=0
opt ProxyUseFdpass=no
opt StreamLocalBindUnlink=no

opt PKCS11Provider=none
opt SecurityKeyProvider=internal

opt KexAlgorithms=mlkem768x25519-sha256,sntrup761x25519-sha512
opt Ciphers=chacha20-poly1305@openssh.com,aes256-gcm@openssh.com
opt MACs=hmac-sha2-512-etm@openssh.com,hmac-sha2-256-etm@openssh.com,umac-128-etm@openssh.com

GIT_HOSTS="gitlab github" set_known_host_options
}


exec_ssh() { ( _git_ssh_env; unset GOAL PIDFILE EXTERNAL_AUTH_SOCK EXTERNAL_AGENT_PID HAS_SOCKET HAS_PIDFILE RUNNING KEYS_LOADED VALID_PID STALE_PID ORPHAN PID_SET PID_SOURCE GOAL_REACHED attempts
  set_args; eval "set -- ${SSH_ARGS} \"\$@\""
      SSH_AGENT_PID="$GIT_SSH_AGENT_PID" SSH_AUTH_SOCK="$GIT_SSH_AUTH_SOCK" \
   exec /usr/bin/ssh -F /dev/null "$@";
   ); }

## Get/Set Environment + PID
_git_ssh_env
maybe_print_startup_info "$@"
# maybe_print_startup_info "$@"
ensure_active_agent
# set_log_file

if [ $# -gt 0 ]; then 
exec_ssh "$@"
fi
)
main "$@"
