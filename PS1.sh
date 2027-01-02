export PROMPT_DIRTRIM=3
#/export PS1='\u@\h:\$\w'
# export PS1='\[\e[36m\]\u\[\e[0m\]@\h:\$\w '
# export PS1='${debian_chroot:+[\[\e[1;31m\]chroot\[\e[0m\]]}\[\e[1;36m\]\u\[\e[90m\]@\[\e[0m\]\h\[\e[90m\]:\[\e[36m\]\w\[\e[0m\]\$ '
#export PS1='\[\033[48;5;231m\]${debian_chroot:+[\[\e[1;31m\]chroot\[\e[0m\033[48;5;231m\]]}\[\e[1;36m\]\u\[\e[90m\]@\[\e[39m\]\h\[\e[90m\]:\[\e[36m\]\w\[\e[0m\]\$ '
#sleep 3
#export PS1='\[\033[48;5;231;38;5;51m\] \W \[\033[0m\] \$ '
export PS1='\[\033[48;5;234m\]${debian_chroot:+[\[\e[1;31m\]chroot\[\e[0m\033[48;5;234m\]]}\[\e[1;36m\]\u\[\e[90m\]@\[\e[39m\]\h\[\e[90m\]:\[\e[36m\]\w\[\e[0m\]\$ '


groot() {
  local git_root
  git_root=$(git rev-parse --show-toplevel 2>/dev/null) || return 1
  cd "$git_root" || return 1
  }
