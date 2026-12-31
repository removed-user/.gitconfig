#!/bin/sh
: "${USER:=$(id -un)}"
: "${HOME:=$(getent passwd "$USER" | cut -d: -f6)}"
: "${UID:=$(getent passwd "$USER" | cut -d: -f3)}"
: "${GID:=$(getent passwd "$USER" | cut -d: -f4)}"
: "${GROUP:=$(getent group "${GID}" | cut -d: -f1)}"
: "${GIT_CONFIG_DIR:=${HOME}/.config/git}"
main() { (
    run_askpass() { (
      get_active_tty() { (
         # TTY lookup:
         # -d: list device nodes
         # -l: long format (owner is $3)
         # -t: sort by time (newest first)
         # -u: Use atime (access time) instead of mtime (modification time)
         ls -dltu /dev/pts/* /dev/tty[0-9]* /dev/ttyv* 2>/dev/null |
         awk -v USER="${USER}" '$3 == USER { print $NF; exit }' 
        ); }
        
      capture_caller_info() { (
            PARENT_COMM=$(ps -p "$PPID" -o comm= 2>/dev/null)
            PARENT_ARGS=$(ps -p "$PPID" -o args= 2>/dev/null)
            ARGS="$@"
            set -- \
                "=== ${TITLE} ===" "" \
                "Script"  "${0##*/} (PID: $$)" \
                "Caller"  "${PARENT_COMM} (PPID: $PPID)" \
                "Command" "${PARENT_ARGS}" \
                "Args"    "${ARGS:-none}" \
                '===========================' ""
                printf '  %-7s: %s\n' "$@" > askpass_helper.log 
                ); }

Request_Action() { (
    read_tty_secret() {
       #Helper: Saves terminal settings
       save_termios() { _OLD_STTY=$(stty -g < "${ACTIVE_TTY}" 2>dev/null); }
       #Helper: restores terminal settings
       restore_termios() { [ -n "${_OLD_STTY}" ] && stty "${_OLD_STTY}" < "${ACTIVE_TTY}" 2>/dev/null; }
       #Helper: Restores terminal echo on ANY exit (normal, error, or signal)
       echo_guard() {
          save_termios
          trap 'restore_termios' EXIT
          trap 'exit 130' INT
          trap 'exit 129' HUP
          trap 'exit 143' TERM
        }
        print_request_message "${Case_name}" "${MESSAGE}"
        echo_guard
        stty -echo < "${ACTIVE_TTY}" 2>/dev/null
        awk '{ print; exit 0 } END { if (NR == 0) exit 1 }' < "${ACTIVE_TTY}" || exit 1
        restore_termios
        printf '\r\n' > "${ACTIVE_TTY}"
    }




    
# With `stty -echo` set: 
# The "terminal driver" swallows the newline/linefeed from pressing Enter
# without advancing the cursor

run_auth_type_branches() {
   print_request_message() { (printf '\a\r\n[%s] %s\r\n' "$1" "$2" > "${ACTIVE_TTY}"; ); }
   
  case "${AUTH_TYPE}" in
    RESIDENT_KEY)
      print_request_message 'FIDO2' "$1"
      exit 0
      ;;
    FIDO2_PIN)
      print_request_message 'FIDO2 PIN' "$1"

      stty -echo < "${ACTIVE_TTY}" 2>/dev/null
      awk '{ print; exit 0 } END { if (NR == 0) exit 1 }' < "${ACTIVE_TTY}" || exit 1
      restore_termios
      printf '\r\n' > "${ACTIVE_TTY}"

      exit 0
   ;;
    ENTER_PASSWORD)
      print_request_message 'PASSWORD' "$1"
      
      stty -echo < "${ACTIVE_TTY}" 2>/dev/null
      awk '{ print; exit 0 } END { if (NR == 0) exit 1 }' < "${ACTIVE_TTY}" || exit 1
      restore_termios
      printf '\r\n' > "${ACTIVE_TTY}"
      exit 0
      ;;
    *)
       print_request_message 'ASKPASS' "Unknown AUTH_TYPE: ${AUTH_TYPE}"
      exit 1
      ;;
  esac
  }

  ACTIVE_TTY=$(get_active_tty)
  if [ -n "${ACTIVE_TTY}" ] && [ -w "${ACTIVE_TTY}" ]; then
     run_auth_type_branches "$@"
     return $?
  else 
     return 1
  fi
); }
Request_Action "$@"
); }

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
              printf "  %-10s\n" "$@" >&2 ); }
              
   if [ "${RUN_ASKPASS:-0}" = "1" ]; then
      return 0; else usage; return 1; fi
        ); }  
        
        should_i_run || return 1
        run_askpass "$@"
); }
main "$@"
