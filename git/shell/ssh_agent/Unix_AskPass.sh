#!/bin/sh
: "${USER:=$(id -un)}"
: "${HOME:=$(getent passwd "$USER" | cut -d: -f6)}"
: "${UID:=$(getent passwd "$USER" | cut -d: -f3)}"
: "${GID:=$(getent passwd "$USER" | cut -d: -f4)}"
: "${GROUP:=$(getent group "${GID}" | cut -d: -f1)}"
: "${GIT_CONFIG_DIR:=${HOME}/.config/git}"
main() { (
DASH_SOURCE=$(realpath -- "$0" 2>/dev/null || readlink -f -- "$0")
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
                "=== Askpass Helper ===" "" \
                "Script:"  "${0##*/} (PID: $$)" \
                "Caller:"  "${PARENT_COMM} (PPID: $PPID)" \
                "Command:" "${PARENT_ARGS}" \
                "Args:"    "${ARGS:-none}" \
                '===========================' "" \
                "ASKPASS DATA:" "SSH" \
                '===========================' "" \
                'SSH_ASKPASS:' "${SSH_ASKPASS}" \
                'SSH_ASKPASS_PROMPT:' "${SSH_ASKPASS_PROMPT}" \
                '===========================' "" \
                "ASKPASS DATA:" "GIT" \
                '===========================' "" \
                'GIT_ASKPASS:' "${GIT_ASKPASS}" \
                'GIT_ASKPASS_PROMPT:' "${GIT_ASKPASS_PROMPT}" \
                '===========================' ""
                printf '  %-7s %s\n' "$@" > logs/askpass_helper.log 
                ); }

      determine_request_type() {
      if [ -n "${SSH_ASKPASS_PROMPT}" ]; then
      PARSE_PROMPT="${SSH_ASKPASS_PROMPT:-}"; FROM_SSH=y
      else
      PARSE_PROMPT="${1:-}"; FROM_SSH=n
      fi
          case "${PARSE_PROMPT}" in
              none)
                  AUTH_TYPE='RESIDENT_KEY'
                  ;;
              *)
                  case "${1:-}" in
                      *[Pp][Ii][Nn]*)
                          AUTH_TYPE='FIDO2_PIN'
                          ;;
                      *[Uu]ser\ presence*|*[Tt]ap\ your\ key*|*[Tt]ouch\ your\ key*)
                          AUTH_TYPE='RESIDENT_KEY'
                          ;;
                      *)
                          AUTH_TYPE='ENTER_PASSWORD'
                          ;;
                  esac
                  ;;
            esac
      }

run_auth_type_branches() {
      print_request_message() { (printf '\a\r\n[%s] %s\r\n' "$1" "$2" > "${ACTIVE_TTY}"; ); }
      read_tty_secret() {
         #Helper: Saves terminal settings
         save_termios() { _OLD_STTY=$(stty -g < "${ACTIVE_TTY}" 2>/dev/null); }
         #Helper: restores terminal settings
         restore_termios() { [ -n "${_OLD_STTY}" ] && stty "${_OLD_STTY}" < "${ACTIVE_TTY}" 2>/dev/null; }
         #Helper: Restores terminal echo on ANY exit (normal, error, or signal)
         terminal_guard() {
            save_termios
            trap 'restore_termios' EXIT
            trap 'restore_termios; exit 130' INT
            trap 'restore_termios; exit 129' HUP
            trap 'restore_termios; exit 143' TERM    
          }
        
          terminal_guard
          stty -echo icanon echonl eof undef < "${ACTIVE_TTY}" 2>/dev/null
          # Strictly line oriented, print input line; quit immediately
          sed -n '1{p;q;}' < "${ACTIVE_TTY}" | grep '^' || exit 1
          # awk '{ print; exit 0 } END { if (NR == 0) exit 1 }' < "${ACTIVE_TTY}" || exit 1

          restore_termios
          # Because of `stty -echo` 
          # The "terminal driver" swallows the [Enter] keys newline/linefeed without advancing the cursor
          #Added echonl stty opt; printf '\r\n' > "${ACTIVE_TTY}"
      }

   
  case "${AUTH_TYPE}" in
    RESIDENT_KEY)
      print_request_message 'FIDO2' "$1"
      exit 0
      ;;
    FIDO2_PIN)
      print_request_message 'FIDO2 PIN' "$1"
      read_tty_secret
      exit 0
   ;;
    ENTER_PASSWORD)
      print_request_message 'PASSWORD' "$1"
      read_tty_secret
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
     capture_caller_info
if [ -z "${AUTH_TYPE}" ]; then determine_request_type "$@"; fi
     run_auth_type_branches "$@"
     return $?
  else 
     return 1
  fi
); }

   should_i_run() { (
      usage() { (
        RED='\033[0;31m'; CLR='\033[0m'
            printf "  %b%-7s%b\n  === Askpass Helper ===\n" "${RED}" "[ERROR]" "${CLR}"  >&2
            set -- \
                'This script is an "AskPass" helper' \
                'It should ONLY be run by -' \
                '1.) other tools/scripts' \
                '2.) Setting `SSH_ASKPASS='"${DASH_SOURCE}"'`' \
                '3.) Setting `RUN_ASKPASS=y`' \
                '===========================' 
              printf "  %-10s\n" "$@" >&2 ); }
              
   if [ "${RUN_ASKPASS:-n}" = "y" ]; then
      return 0; else usage; return 1; fi
        ); }  
        
        should_i_run || return 1
        run_askpass "$@"
); }
set -x
main "$@"
set +x
# GIT_ASKPASS        : Path to helper invoked by Git for HTTPS credentials (passes prompt in $1; ignores SSH/FIDO2).
# SSH_ASKPASS        : Path to helper invoked by OpenSSH (ssh / ssh-keygen) for passphrases, FIDO2 PINs, and key taps.
# SSH_ASKPASS_PROMPT : Set by OpenSSH (8.4+) to indicate prompt mode:
#                        - "none"    : Informational prompt only (e.g., FIDO2 tap / user presence; expects no input)
#                        - "confirm" : Yes/No confirmation prompt (exit 0 = yes, non-zero = no)
#                        - <unset>   : Standard secret input (reads passphrase or FIDO2 PIN from stdout)
# GIT_ASKPASS_PROMPT : Not a standard variable set by Git itself—only a convention used by a few third-party credential helpers/GUIs.
