#!/bin/dash
set -eu
DASH_SOURCE=$(realpath -- "$0" 2>/dev/null || readlink -f -- "$0")
SCRIPT_DIR=$(dirname -- "$DASH_SOURCE")
# PREFIX="$(git rev-parse --show-prefix)"
TARGET_DIR=$(realpath -- "$HOME/.config/git" 2>/dev/null || readlink -f -- "$HOME/.config/git")

get_git_config_dir() { ( DASH_SOURCE=$(realpath -- "$0" 2>/dev/null || readlink -f -- "$0"); git -C "$(dirname -- "$DASH_SOURCE")" rev-parse --show-toplevel | sed 's|/$||; /^$/s|^|.|'); }
CONFIG_ROOT_DIR="$(get_git_config_dir)"

sudo git config --file=/root/.gitconfig protocol.allow never
sudo git config --file=/root/.gitconfig protocol.file.allow always

git_dir_init() { (
cd "$SCRIPT_DIR" 

   git init --separate-git-dir "${TARGET_DIR}/.git"
); }

# 3. Check if SCRIPT_DIR is at or inside "$HOME/.config/git"
## TARGET_DIR=$(realpath -- "${GIT_CONFIG_DIR}" 2>/dev/null || readlink -f -- "${GIT_CONFIG_DIR}" )
## case "$SCRIPT_DIR/" in
##     "$TARGET_DIR/"*) return 0 2>/dev/null ;; esac 
## ); }




[ -e "$HOME/.gitconfig" ] && mv "$HOME/.gitconfig" "$HOME/.gitconfig.bak"
[ ! -d "$HOME/.ssh" ] && mkdir "$HOME/.ssh"

case "$SCRIPT_DIR" in
"$TARGET_DIR") return 0 2>/dev/null ;; 
     *) 
 rm -rf "${TARGET_DIR}" || true
 [ ! -d "${TARGET_DIR}" ] && mkdir -p "${TARGET_DIR}"
 git_dir_init
 cd "${TARGET_DIR}"
 ;; 
    esac 

git reset --hard HEAD
git pull
