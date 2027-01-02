#!/bin/dash 
set -e
THIS_FILES_PATH=$(2>/dev/null realpath -- "$0" || 2>/dev/null readlink -f -- "$0")
SCRIPT_DIR=$(dirname -- "$THIS_FILES_PATH")

cd "$SCRIPT_DIR"
git reset --hard origin/main
git clean -fd
git pull 
set_exec() ( find "${SCRIPT_DIR}" -name '.git' -prune -o \( -name '*.sh' -o -name '*.bash' -o -name '*.dash' -o -name '*.awk' \) -exec chmod +x {} \; )
export PROMPT_DIRTRIM=3
#/export PS1='\u@\h:\$\w'
export PS1='\[\e[36m\]\u\[\e[0m\]@\h:\$\w '
set_exec
cd -
