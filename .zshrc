# The loader for this config, read by every interactive shell. Sources each top-level
# *.zsh file in this folder in alphabetical order (00-p10k-instant.zsh first) and times it.
# Silent by default; set ZDOT_VERBOSE=1 (or run `zdot -v`, see 90-zdot.zsh) to print a
# report of each file with its status and load time.
#
# The loop runs at the top level on purpose: sourcing the snippets from inside
# a function would make their `typeset` variables (e.g. `typeset -U path`) local.

# Print rich console markup ("[bold red]text[/]") through rich-cli; without
# rich-cli, strip the tags and print plain text. Extra arguments go to `print`
# in the fallback (e.g. -u2) and are ignored by rich, so redirect as well.
_zdot_print() {
  emulate -L zsh
  setopt extendedglob
  local text=$1; shift
  if (( $+commands[rich] )); then
    rich --print -- "$text"
  else
    # Delete the markup tags: [/] and [word ...] such as [bold red] (# means "repeat" here).
    print -r "$@" -- "${text//\[(\/|[a-z][a-z0-9 #]#)\]/}"
  fi
}

# zsh/datetime provides $EPOCHREALTIME (seconds since 1970, with decimals) for the timings.
zmodload zsh/datetime
_zdot_v=${ZDOT_VERBOSE:-0}
_zdot_t0=$EPOCHREALTIME
_zdot_fail=0
# The report is collected and printed once at the end: one rich-cli call
# instead of one per line, so its start-up cost doesn't skew the timings.
_zdot_out=("[bold cyan]zdot[/] loading [underline]${ZDOTDIR:-$HOME/.config/.zsh}[/]")

# The 1Password shell plugins (which wrap `claude` and `brew` in `op plugin run`) are
# not loaded on this machine. To turn them on, append "$HOME/.config/op/plugins.sh"
# to the list below, as the ThinkPad config does.
# (N): no error if nothing matches. Dotfiles and subfolders are never matched.
for _zdot_f in "${ZDOTDIR:-$HOME/.config/.zsh}"/*.zsh(N); do
  # :t keeps only the file name.
  _zdot_n=${_zdot_f:t}
  _zdot_skip=
  if [[ $_zdot_n == p10k.zsh ]]; then
    _zdot_skip='sourced by 40-p10k.zsh'
  elif [[ $_zdot_n == 00-p10k-instant.zsh ]] && (( _zdot_v )); then
    _zdot_skip='off in verbose mode'   # instant prompt would swallow the report
  elif [[ ! -r $_zdot_f ]]; then
    _zdot_skip='not found'
  fi
  # In the report lines, ${(r:24:)name} pads the name to 24 columns so they line up.
  if [[ -n $_zdot_skip ]]; then
    _zdot_out+=("  [yellow]skip[/]  ${(r:24:)_zdot_n}            [dim]${_zdot_skip}[/]")
    continue
  fi

  _zdot_t=$EPOCHREALTIME
  source "$_zdot_f"
  _zdot_rc=$?
  _zdot_ms=$(printf '%7.1f' $(( (EPOCHREALTIME - _zdot_t) * 1000 )))
  if (( _zdot_rc )); then
    (( _zdot_fail++ ))
    _zdot_out+=("  [bold red]FAIL[/]  ${(r:24:)_zdot_n} $_zdot_ms ms  [red]exit ${_zdot_rc}[/]")
    (( _zdot_v )) || _zdot_print "[bold red]zdot:[/] $_zdot_n exited $_zdot_rc (run [bold]zdot -c[/] for details)" -u2 >&2
  else
    _zdot_out+=("  [green]ok[/]    ${(r:24:)_zdot_n} $_zdot_ms ms")
  fi
done

if (( _zdot_v )); then
  _zdot_ms=$(printf '%.1f' $(( (EPOCHREALTIME - _zdot_t0) * 1000 )))
  if (( _zdot_fail )); then
    _zdot_out+=("[bold cyan]zdot[/] done in [bold]$_zdot_ms ms[/], [bold red]$_zdot_fail failed[/]")
  else
    _zdot_out+=("[bold cyan]zdot[/] done in [bold]$_zdot_ms ms[/], [green]0 failed[/]")
  fi
  # (F) joins the report lines with newlines.
  _zdot_print "${(F)_zdot_out}"
fi
unset _zdot_v _zdot_t0 _zdot_t _zdot_f _zdot_n _zdot_skip _zdot_rc _zdot_ms _zdot_fail _zdot_out
unset ZDOT_VERBOSE   # one-shot: don't leak into child shells

# pnpm (appended by `pnpm setup`). Outside the loop, so `zdot -v` doesn't time it.
export PNPM_HOME='/Users/maxludden/Library/pnpm'
case ":$PATH:" in
  ":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end
