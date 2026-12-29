
# git config core.sshCommand 'f() { sh /path/to/your/file "$@" >&2; exec ssh -v "$@"; }; f'
f() { sh -c git/shell/ssh_agent/ssh_command.sh "$@" >&2; }; f
