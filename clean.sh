#!/bin/dash 
set -e
THIS_FILES_PATH=$(2>/dev/null realpath -- "$0" || 2>/dev/null readlink -f -- "$0")
SCRIPT_DIR=$(dirname -- "$THIS_FILES_PATH")

cd "$SCRIPT_DIR"
git reset --hard origin/HEAD
git clean -fd
git pull 
set_exec() ( find "${SCRIPT_DIR}" -name '.git' -prune -o \( -name '*.sh' -o -name '*.bash' -o -name '*.dash' -o -name '*.awk' \) -exec chmod +x {} \; )

set_exec
cd -
