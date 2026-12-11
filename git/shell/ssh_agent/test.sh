PARENT_COMM=$(ps -p "$PPID" -o comm= 2>/dev/null)
CURRENT_COMM=$(ps -p "$$" -o comm= 2>/dev/null)

case "${CURRENT_COMM}" in
    bash)
        export -f set_env git_agent git_add
        ;;
    dash|sh|zsh)
        # Already defined in current shell via sourcing; export -f unsupported
        ;;
esac
