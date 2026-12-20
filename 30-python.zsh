# Python tooling: uv manages interpreters and environments (no shims or init needed;
# uv installs its executables into ~/.local/bin, which 00-path.zsh puts on PATH).
# The completion system itself is started by 25-completion.zsh.
if (( $+commands[uv] )); then
  # Cached by _zdot_cached (25-completion.zsh); regenerated when uv is upgraded.
  # Skipped when 25-completion.zsh is absent (setup.sh does not write that file).
  if (( $+functions[_zdot_cached] )); then
    _zdot_cached uv-completion uv generate-shell-completion zsh
    if (( $+commands[uvx] )); then _zdot_cached uvx-completion uvx --generate-shell-completion zsh; fi
  fi

  # Fetch the PyPI token from 1Password only when publishing, so startup stays
  # fast and the token never sits in the environment or on disk.
  uv() {
    if [[ "$1" == publish && -z "$UV_PUBLISH_TOKEN" ]] && (( $+commands[op] )); then
      # VAR=value cmd sets VAR for that one command only. `command uv` runs the real uv,
      # not this function.
      UV_PUBLISH_TOKEN="$(op read --no-newline 'op://Dev/PyPI Nov 2026/token')" command uv "$@"
    else
      command uv "$@"
    fi
  }
fi
