# iTerm2 shell integration and CLI utilities (imgcat, it2copy, ...). macOS only.
if [[ $OSTYPE == darwin* ]]; then
  _zd="${ZDOTDIR:-$HOME/.config/.zsh}"
  if [[ -r $_zd/.iterm2_shell_integration.zsh ]]; then source "$_zd/.iterm2_shell_integration.zsh"; fi
  if [[ -d $_zd/.iterm2 ]]; then path=("$_zd/.iterm2" $path); fi
  unset _zd
fi
