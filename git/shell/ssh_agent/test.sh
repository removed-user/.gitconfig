PARENT_COMM=$(ps -p "$PPID" -o comm= 2>/dev/null)
CURRENT_COMM=$(ps -p "$$" -o comm= 2>/dev/null)

case "${CURRENT_COMM}" in
    bash)
 # rg over each of these 
  ## set_env git_agent git_add
  ## replace set_env with git_env, and prefix all with _
  ## eg: _git_env; that way they're not obnoxious, and can be set inside convinient git aliases
        export -f set_env git_agent git_add
        ;;
    dash|sh|zsh)
        # Already defined in current shell via sourcing; export -f unsupported
        ;;
esac

printf '%s: %s\n' \
PARENT_COMM "${PARENT_COMM}" CURRENT_COMM  "${CURRENT_COMM}"
