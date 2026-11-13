# Python tooling: uv manages interpreters and environments (no shims or init needed;
# uv installs its executables into ~/.local/bin, which 00-path.zsh puts on PATH).
if (( $+commands[uv] )); then
  # Tab completion needs the completion system; start it if nothing has yet.
  (( $+functions[compdef] )) || { autoload -Uz compinit && compinit -d "${ZDOTDIR:-$HOME/.config/.zsh}/.zcompdump" }
  eval "$(uv generate-shell-completion zsh)"
  (( $+commands[uvx] )) && eval "$(uvx --generate-shell-completion zsh)"
fi
