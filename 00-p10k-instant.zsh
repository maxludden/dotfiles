# Powerlevel10k instant prompt. Named 00-p10k-instant so the loader sources it first
# ("00-p1" sorts before "00-pa"th): the prompt draws before brew shellenv, vivid, etc.
# Nothing before it may print.
# The cache file is named after your user: ${(%):-%n} prompt-expands %n, the user name.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi
