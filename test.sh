
# git config core.sshCommand 'f() { sh git/shell/ssh_agent/ssh_command.sh "$@" >&2; }; f'
f() { sh -c git/shell/ssh_agent/ssh_command.sh "$@" >&2; }; f
