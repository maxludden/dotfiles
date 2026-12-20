# zdot: reload this zsh config, optionally showing what gets loaded.
# Pure zsh, so it behaves the same on macOS and on Ubuntu/WSL2.
# Output goes through _zdot_print (defined in .zshrc): rich-cli when installed.
zdot() {
  emulate -L zsh
  local -a verbose check help
  # zparseopts stores each flag found in its array (v=verbose: -v goes into $verbose), so
  # $#verbose is 1 when -v was given. -D removes parsed flags from $@, -E allows them
  # anywhere, -F fails on unknown flags.
  zparseopts -D -E -F -- v=verbose -verbose=verbose c=check -check=check h=help -help=help || return 2
  if (( $#help || $# )); then
    _zdot_print "[bold cyan]usage:[/] [bold]zdot[/] [-v|--verbose] [-c|--check] [-h|--help]

  [dim](no flags)[/]     reload the config by replacing this shell with a fresh one
  [green]-v, --verbose[/]  reload, then print each file with its status and load time
  [green]-c, --check[/]    load the config verbosely in a throwaway shell; this shell is untouched

[dim]Reloading starts a new shell: exported variables survive; unexported ones,
functions defined by hand, and background jobs do not.[/]"
    # Exit 2 when stray arguments caused the usage message, 0 for --help.
    return $(( $# ? 2 : 0 ))
  fi
  if (( $#check )); then
    ZDOT_VERBOSE=1 zsh -i -c exit
    return
  fi
  # $jobstates lists this shell's background jobs; exec would kill them.
  if (( ${#jobstates} )); then
    _zdot_print "[bold red]zdot:[/] you have background jobs; finish or disown them first" -u2 >&2
    return 1
  fi
  (( $#verbose )) && export ZDOT_VERBOSE=1
  # macOS terminals start login shells; keep that so .zprofile is read again.
  if [[ -o login ]]; then exec zsh -l; else exec zsh; fi
}
