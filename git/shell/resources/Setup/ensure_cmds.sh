    chkcmd = command -v 
    today = date +%Y-%m-%d

# Generic if/else helper:
    # Usage: git _run_setup_helper if_cmd <command_to_check> <command_if_true> [command_if_false]
    if_cmd() (
    if command -v "$1" >/dev/null 2>&1; then return 0; else echo missing command "$1"; fi
)


require_pkg() (
    libfido2-tools 
    fido2-token fido2-cred fido2-assert

    
    ripgrep 
    rg
    
    neovim 
    nvim
    
    fzf 
    
    fzf
    )
