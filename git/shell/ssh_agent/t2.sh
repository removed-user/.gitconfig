case "$0" in
    *ssh_command.sh*)
        # Sourced by ssh_command.sh (parent is git)
        ;;
    bash|-bash)
        # Sourced by interactive/non-interactive bash
        export -f set_env git_agent git_add
        ;;
    dash|-dash|sh|-sh)
        # Sourced by dash/sh
        ;;
        *)
echo $0
        ;;
esac
