#!/bin/dash
if_cmd() (
    if command -v "$1" >/dev/null 2>&1; then return 0; 
    else 
    echo missing command "$1"
    fi
)

require_pkg() (
case "${1}" in
    fido2-token|fido2-cred|fido2-assert) 
    PKG='libfido2-tools' ;;
    rg|ripgrep)
    PKG='ripgrep' ;;
    nvim|neovim)
    PKG='neovim' ;;
     fzf)
    PKG='fzf' ;;
    bat|batcat)
    PKG='bat batcat' ;;
    ssh-sk-helper|ssh-pkcs11-helper|ssh-keygen|ssh-keyscan|ssh-keysign|ssh|ssh-add|ssh-agent|ssh-argv0|ssh-copy-id)
    PKG='openssh-client' ;;
esac
    )
