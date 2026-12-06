#!/bin/dash
set -e
DASH_SOURCE=$(realpath -- "$0" 2>/dev/null || readlink -f -- "$0")
SCRIPT_DIR=$(dirname -- "$DASH_SOURCE")
PREV_DIR=$(pwd)

[ -e "$HOME/.gitconfig" ] && mv "$HOME/.gitconfig" "$HOME/.gitconfig.bak"


[ ! -d "$HOME/.ssh" ] && mkdir "$HOME/.ssh"
[ ! -d "$HOME/.config" ] && mkdir -p "$HOME/.config"
if [ "$SCRIPT_DIR" != "$HOME/.config/git" ];
then
rm -rf "$HOME/.config/git" || true
mkdir -p "$HOME/.config/git"

cd "$SCRIPT_DIR"
git init --separate-git-dir "$HOME/.config/git/.git"
cd "$HOME/.config/git"
fi
git reset --hard HEAD
git pull
