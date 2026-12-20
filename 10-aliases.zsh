# Defines the `dev` alias, exports $ALIASES (the path of .aliases) and sources .aliases.
alias dev="cd ~/dev"
export ALIASES="${ZDOTDIR:-$HOME/.config/.zsh}/.aliases"
# `if` (not `&&`) so a missing .aliases leaves exit status 0 and the loader doesn't report a failure.
if [[ -r $ALIASES ]]; then source "$ALIASES"; fi
