#!/bin/sh
: "${USER:=$(id -un)}"
: "${HOME:=$(getent passwd "$USER" | cut -d: -f6)}"
: "${UID:=$(getent passwd "$USER" | cut -d: -f3)}"
: "${GID:=$(getent passwd "$USER" | cut -d: -f4)}"
: "${GROUP:=$(getent group "${GID}" | cut -d: -f1)}"
: "${GIT_CONFIG_DIR:=${HOME}/.config/git}"
main() { (

should_i_run() { (
      usage() { (
        RED='\033[0;31m'; CLR='\033[0m'
            printf "  %b%-7s%b\n  === Askpass Helper ===\n" "${RED}" "[ERROR]" "${CLR}"  >&2
            set -- \
                'This script is an "AskPass" helper' \
                'It should ONLY be run by -' \
                '1.) other tools/scripts' \
                '2.) Setting `ASKPASS_HELPER=path/to/this/script`' \
                '3.) Setting `RUN_ASKPASS=1`' \
                '===========================' 
              printf "  %-10s\n" "$@" >&2
            ); }
            if [ "${RUN_ASKPASS:-0}" = "1" ]; then
               return 0
            else
               usage 
               return 1
            fi
        ); }


      process_info() { (
            PARENT_ARGS=$(ps -p "$PPID" -o args= 2>/dev/null)
            ARGS="$@"
            set -- \
                "=== ${TITLE} ===" "" \
                "Script"  "${0##*/} (PID: $$)" \
                "Caller"  "${PARENT_COMM} (PPID: $PPID)" \
                "Command" "${PARENT_ARGS}" \
                "Args"    "${ARGS:-none}" \
                '===========================' ""
                printf '  %-7s: %s\n' "$@" ); }

  # POSIX-agnostic active TTY lookup:
  # -d: list device nodes themselves
  # -l: long format (exposes owner in $3)
  # -t: sort by modification time (newest first)
  # -u: replace mtime with access time (atime) for both display and sorting
  get_active_tty() ( ls -dltu /dev/pts/* /dev/tty[0-9]* /dev/ttyv* 2>/dev/null |
    awk -v USER="${USER}" '$3 == USER { print $NF; exit }' 
    )

Request_Action() { (
  # Helper: restores terminal echo on ANY exit (normal, error, or signal)
   echo_guard() {
    _GUARD_TTY="$1"
      trap 'stty echo < "${_GUARD_TTY}" 2>/dev/null' EXIT
      trap 'exit 130' INT
      trap 'exit 129' HUP
      trap 'exit 143' TERM
    }
    
# request_message() { (
#    printf '\a\r\n[FIDO2] %s\r\n' "$1" > "${ACTIVE_TTY}"
# ); }

# With `stty -echo` set: 
# The "terminal driver" swallows the newline/linefeed from pressing Enter
# without advancing the cursor

run_auth_type_branches() {
  case "${AUTH_TYPE}" in
    RESIDENT_KEY)
      printf '\a\r\n[FIDO2] %s\r\n' "$1" > "${ACTIVE_TTY}"
      exit 0
      ;;
    FIDO2_PIN)
      echo_guard "${ACTIVE_TTY}"
      printf '\a\r\n[FIDO2 PIN] %s ' "$1" > "${ACTIVE_TTY}"
      
      stty -echo < "${ACTIVE_TTY}" 2>/dev/null
      awk '{ print; exit 0 } END { if (NR == 0) exit 1 }' < "${ACTIVE_TTY}" || exit 1
      stty echo < "${ACTIVE_TTY}" 2>/dev/null
      printf '\r\n' > "${ACTIVE_TTY}"

      exit 0
   ;;
    ENTER_PASSWORD)
      echo_guard "${ACTIVE_TTY}"
      printf '\a\r\n[PASSWORD] %s ' "$1" > "${ACTIVE_TTY}"

      stty -echo < "${ACTIVE_TTY}" 2>/dev/null
      awk '{ print; exit 0 } END { if (NR == 0) exit 1 }' < "${ACTIVE_TTY}" || exit 1
      stty echo < "${ACTIVE_TTY}" 2>/dev/null
      printf '\r\n' > "${ACTIVE_TTY}"
   
      exit 0
      ;;
    *)
      printf '[ASKPASS] Unknown AUTH_TYPE: %s\n' "${AUTH_TYPE}" > "${ACTIVE_TTY}"
      exit 1
      ;;
  esac
  }

  ACTIVE_TTY=$(get_active_tty)
  if [ -n "${ACTIVE_TTY}" ] && [ -w "${ACTIVE_TTY}" ]; then
     run_auth_type_branches
     return $?
  else 
     return 1
  fi
); }
should_i_run || return 1


Request_Action "$@"
); }
main "$@"
