## add git alias hooks for _git_ssh_env _git_agent _git_add

# Sourced by 
  ## ssh_command.sh (parent is git) 
  ## bash
  ## sh

case "$0" in
    *ssh_command.sh*) ;;
          dash|-dash) ;;
          bash|-bash) export -f _git_ssh_env _git_agent _git_add ;;
              sh|-sh) ;;
            zsh|-zsh)         ;;
                   *) echo $0 ;;
esac



#####
PARENT_COMM=$(ps -p "$PPID" -o comm= 2>/dev/null)
CURRENT_COMM=$(ps -p "$$" -o comm= 2>/dev/null)

case "${CURRENT_COMM}" in
    bash|-bash) export -f _git_ssh_env _git_agent _git_add ;;
    dash|sh) ;;
    zsh|-zsh)     ;;
esac

printf '%s: %s\n' PARENT_COMM "${PARENT_COMM}" CURRENT_COMM  "${CURRENT_COMM}"
