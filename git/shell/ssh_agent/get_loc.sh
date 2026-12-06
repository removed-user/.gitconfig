#!/bin/dash
SCRIPT_PATH=$(realpath -- "$0" 2>/dev/null || readlink -f -- "$0")
SCRIPT_DIR=$(dirname -- "$SCRIPT_PATH")
printf '%s\n' "$SCRIPT_DIR"
