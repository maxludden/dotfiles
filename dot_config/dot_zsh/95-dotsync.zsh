# dotsync: the weekly dotfiles sync (dotsync itself lives in ~/.local/bin/dotsync).
# launchd (macOS) or a systemd user timer (Linux/WSL) runs `dotsync --scheduled` weekly.
# This file adds two things for machines that were asleep or have no scheduler:
#   1. catch-up: if the last attempt is over 8 days old, sync quietly in the background;
#   2. notice: at most once a day, ask `dotsync --check` (no network) for problems older
#      than a week, and print them above the first prompt, at most once a week.
# Nothing here prints during startup, so the p10k instant prompt stays happy.
(( $+commands[dotsync] )) || return 0
zmodload -F zsh/datetime p:EPOCHSECONDS

typeset -g _dotsync_state="${XDG_STATE_HOME:-$HOME/.local/state}/dotsync"

# _dotsync_age <file>: seconds since the time stored in <file> (huge when missing).
_dotsync_age() {
  local t
  [[ -r $_dotsync_state/$1 ]] && t=$(<$_dotsync_state/$1)
  print -r -- $(( EPOCHSECONDS - ${t:-0} ))
}

if (( $(_dotsync_age last-attempt) > 8 * 86400 )); then
  # &! starts it in the background, already disowned, so no job notice appears.
  dotsync --scheduled >/dev/null 2>&1 &!
fi

_dotsync_notice() {
  emulate -L zsh
  add-zsh-hook -d precmd _dotsync_notice   # first prompt only
  (( $(_dotsync_age last-check) > 86400 )) || return 0
  mkdir -p $_dotsync_state && print -r -- $EPOCHSECONDS >| $_dotsync_state/last-check
  (( $(_dotsync_age last-notice) > 7 * 86400 )) || return 0
  local out
  out=$(dotsync --check 2>/dev/null) && return 0
  [[ -n $out ]] || return 0
  print -r -- $EPOCHSECONDS >| $_dotsync_state/last-notice
  _zdot_print "[bold yellow]dotfiles:[/] ${${(f)out}[1]}"
  (( ${#${(f)out}} > 1 )) && _zdot_print "[dim]  …and $(( ${#${(f)out}} - 1 )) more: run [bold]dotsync[/][/]"
  return 0
}
autoload -Uz add-zsh-hook
add-zsh-hook precmd _dotsync_notice
