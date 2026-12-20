# Powerlevel10k: sources the theme (installed by Homebrew/Linuxbrew), then the config in p10k.zsh.
export POWERLEVEL9K_CONFIG_FILE="${ZDOTDIR:-$HOME/.config/.zsh}/p10k.zsh"
_p10k_theme="${HOMEBREW_PREFIX:-}/share/powerlevel10k/powerlevel10k.zsh-theme"
[[ -r $_p10k_theme ]] && source "$_p10k_theme"
[[ -r $POWERLEVEL9K_CONFIG_FILE ]] && source "$POWERLEVEL9K_CONFIG_FILE"
unset _p10k_theme
