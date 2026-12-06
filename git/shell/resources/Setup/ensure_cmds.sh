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
    rg)
    PKG='ripgrep' ;;
    nvim)
    PKG='neovim' ;;
     fzf)
    PKG='fzf' ;;
     bat|batcat)
    PKG='bat batcat' ;;
         ssh)
    PKG='openssh-client' ;;
esac
    )
