# old slow one
# if is-macos; then
#     eval "$(ssh-agent -s >/dev/null)"
# # install keychain for ssh key management on Linux (optional)
# elif command -v keychain >/dev/null 2>&1; then
#     eval "$(keychain --quiet --eval --agents ssh id_ed25519)"
# else
#     export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/ssh-agent.socket"
# fi

# gemini speedup
if ! is-macos; then
  # Reuse systemd / desktop socket if one isn't already exported, else use a fixed path
  if [[ -z "$SSH_AUTH_SOCK" ]]; then
    if [[ -n "$XDG_RUNTIME_DIR" && -S "$XDG_RUNTIME_DIR/ssh-agent.socket" ]]; then
      export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/ssh-agent.socket"
    else
      export SSH_AUTH_SOCK="$HOME/.ssh/agent.sock"
    fi
  fi

  # If using our fixed socket path, start ssh-agent only when the socket is missing or dead
  if [[ "$SSH_AUTH_SOCK" == "$HOME/.ssh/agent.sock" ]]; then
    if [[ ! -S "$SSH_AUTH_SOCK" ]]; then
      mkdir -p -m 700 "$HOME/.ssh"
      eval "$(ssh-agent -a "$SSH_AUTH_SOCK" -s)" >/dev/null
    else
      # Guard against a stale socket left behind after a WSL shutdown / crash
      ssh-add -l >/dev/null 2>&1
      if (( $? == 2 )); then
        rm -f "$SSH_AUTH_SOCK"
        eval "$(ssh-agent -a "$SSH_AUTH_SOCK" -s)" >/dev/null
      fi
    fi
  fi
fi

