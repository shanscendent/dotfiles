# Add bash completions for extra tools
# note: really slow! (400ms on vm)
# autoload -U +X bashcompinit && bashcompinit
# # terraform
# if command -v terraform >/dev/null 2>&1; then
#   complete -o nospace -C "$(command -v terraform)" terraform
# fi
# # linode-cli
# if command -v linode-cli >/dev/null 2>&1; then
#   source <(linode-cli completion bash)
# fi

# gemini lazy loading on tab
(( $+functions[compdef] )) || return 0
(( $+commands[terraform] || $+commands[linode-cli] )) || return 0

_ensure_bashcompinit() {
  (( $+functions[complete] )) || {
    autoload -U +X bashcompinit && bashcompinit
  }
}

# terraform: defer bashcompinit + registration until first `terraform` Tab press
if (( $+commands[terraform] )); then
  _lazy_terraform_comp() {
    unset '_comps[terraform]'
    unfunction _lazy_terraform_comp
    _ensure_bashcompinit
    complete -o nospace -C "$commands[terraform]" terraform
    [[ -n "${_comps[terraform]}" ]] && eval "${_comps[terraform]}"
  }
  compdef _lazy_terraform_comp terraform
fi

# linode-cli: defer Python completion generation until first `linode-cli` Tab press
if (( $+commands[linode-cli] )); then
  _lazy_linode_cli_comp() {
    setopt localoptions no_aliases
    unset '_comps[linode-cli]' '_comps[linode]'
    unfunction _lazy_linode_cli_comp
    _ensure_bashcompinit
    source <("$commands[linode-cli]" completion bash)
    [[ -n "${_comps[linode-cli]}" ]] && eval "${_comps[linode-cli]}"
  }
  compdef _lazy_linode_cli_comp linode-cli linode
fi

