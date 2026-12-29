print_info() (
    PARENT_COMM=$(ps -p "$PPID" -o comm= 2>/dev/null)
    PARENT_ARGS=$(ps -p "$PPID" -o args= 2>/dev/null)
            FORMAT='  %-7s: %s\n'
            set -- \
                "Script"  "${0##*/} (PID: $$)" \
                "Caller"  "${PARENT_COMM} (PPID: $PPID)" \
                "Command" "${PARENT_ARGS}" \
                "Args"    "${*:-none}"

            {
                printf '=== SSH Wrapper Startup ===\n'
                # shellcheck disable=SC2059
                printf "${FORMAT}" "$@"
                printf '===========================\n'
            } | tee t
)
print_info 
