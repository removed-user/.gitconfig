#!/bin/sh
: "${USER:=$(id -un)}"
: "${HOME:=$(getent passwd "$USER" | cut -d: -f6)}"
: "${UID:=$(getent passwd "$USER" | cut -d: -f3)}"
: "${GID:=$(getent passwd "$USER" | cut -d: -f4)}"
: "${GROUP:=$(getent group "${GID}" | cut -d: -f1)}"
: "${GIT_CONFIG_DIR:=${HOME}/.config/git}"
Request_Action() { (
if [ "${_INTERNAL_ASKPASS:-}" = "1" ]; then

  # POSIX-agnostic active TTY lookup:
  # -d: list device nodes themselves
  # -l: long format (exposes owner in $3)
  # -t: sort by modification time (newest first)
  # -u: replace mtime with access time (atime) for both display and sorting
  ACTIVE_TTY=$(
    ls -dltu /dev/pts/* /dev/tty[0-9]* /dev/ttyv* 2>/dev/null |
    awk -v USER="${USER}" '$3 == USER { print $NF; exit }'
  )

  if [ -n "${ACTIVE_TTY}" ] && [ -w "${ACTIVE_TTY}" ]; then
    printf '\a\r\n[FIDO2] %s\r\n' "$1" > "${ACTIVE_TTY}"
  fi
  exit 0
fi

); }
Request_Action "$@"
