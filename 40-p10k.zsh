# Powerlevel10k theme (installed by Homebrew/Linuxbrew)
export POWERLEVEL9K_CONFIG_FILE="${ZDOTDIR:-$HOME/.config/.zsh}/p10k.zsh"
_p10k_theme="${HOMEBREW_PREFIX:-}/share/powerlevel10k/powerlevel10k.zsh-theme"
[[ -r $_p10k_theme ]] && source "$_p10k_theme"
[[ -r $POWERLEVEL9K_CONFIG_FILE ]] && source "$POWERLEVEL9K_CONFIG_FILE"
unset _p10k_theme
