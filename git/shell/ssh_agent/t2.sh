## add git alias hooks for _git_ssh_env _git_agent _git_add
main() (
   PARENT_COMM=$(ps -p "$PPID" -o comm= 2>/dev/null)
   PARENT_ARGS=$(ps -p "$PPID" -o args= 2>/dev/null)
   CURRENT_COMM=$(ps -p "$$" -o comm= 2>/dev/null)
   CURRENT_ARGS=$(ps -p "$$" -o args= 2>/dev/null)

#case "${CURRENT_COMM}" in
case "$0" in
    *ssh_command.sh*) ;;
          dash|-dash) ;;
          bash|-bash) export -f _git_ssh_env _git_agent _git_add ;;
              sh|-sh) ;;
            zsh|-zsh)         ;;
                   *) echo $0 ;;
esac

     print_var() (
       for _var in "$@"; do
        eval "printf '%s: %s\n' \"\$_var\" \"\${$_var}\""
         done
    )
    
print_var PARENT_COMM PARENT_ARGS CURRENT_COMM CURRENT_ARGS

#printf '%s: %s\n' PARENT_COMM "${PARENT_COMM}" CURRENT_COMM  "${CURRENT_COMM}"


#   maybe_print_startup_info() { (
#       PARENT_COMM=$(ps -p "$PPID" -o comm= 2>/dev/null)
#      PARENT_ARGS=$(ps -p "$PPID" -o args= 2>/dev/null)
#       case "${CALLER}" in
#           git) ;;
#             *)
#           printf '=== SSH Wrapper Startup ===\n' >&2
#           printf '  Script : %s (PID: %s)\n' "${0##*/}" "$$" >&2
#           printf '  Caller : %s (PPID: %s)\n' "${PARENT_COMM}" "$PPID" >&2
#           printf '  Command: %s\n' "${PARENT_ARGS}" >&2
#           printf '  Args   : %s\n' "${*:-none}" >&2
#           printf '===========================\n' >&2 ;;
#        esac
#         ); }

)
main "$@"
