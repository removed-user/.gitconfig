if [ "${_INTERNAL_ASKPASS:-}" = 1 ]; then
  # Find the most recently active terminal owned by $USER
  active_tty=$(ps -u "$USER" -o tty=,etimes= | awk '$1 != "?" {print $2, "/dev/"$1}' | sort -n | awk 'NR==1 {print $2}')
  if [ -n "$active_tty" ] && [ -w "$active_tty" ]; then
    printf '\a\n[FIDO2] %s\n' "$1" > "$active_tty"
  fi
  exit 0
fi



active_tty=$(stat -c '%X %U %n' /dev/pts/* /dev/tty[0-9]* 2>/dev/null \
  | awk -v u="$USER" '$2 == u {print $1, $3}' \
  | sort -rn \
  | awk 'NR==1 {print $2}')
