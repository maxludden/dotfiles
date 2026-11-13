# Loads $ZDOTDIR/.aliases
alias dev="cd ~/dev"
[[ -r "${ZDOTDIR:-$HOME/.config/.zsh}/.aliases" ]] && source "${ZDOTDIR:-$HOME/.config/.zsh}/.aliases"
