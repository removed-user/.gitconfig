#!/bin/dash
SCRIPT_PATH=$(realpath -- "$0" 2>/dev/null || readlink -f -- "$0")
SCRIPT_DIR=$(dirname -- "$SCRIPT_PATH")

# 2. Set USER and HOME if unset
: "${USER:=$(id -un)}"
: "${HOME:=$(getent passwd "$USER" | cut -d: -f6)}"
export USER HOME

# 3. Check if SCRIPT_DIR is at or inside "$HOME/.config/git"
TARGET_DIR=$(realpath -- "$HOME/.config/git" 2>/dev/null || readlink -f -- "$HOME/.config/git")

case "$SCRIPT_DIR/" in
    "$TARGET_DIR/"*)
        return 0 2>/dev/null || exit 0
        ;;
esac
