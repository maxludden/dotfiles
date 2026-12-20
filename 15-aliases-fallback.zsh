# Fallbacks so the everyday aliases still work when optional tools are missing.
# (Loaded after .aliases, so it only overrides when the tool really is absent.)
# $+commands[x] is 1 when x is on PATH, 0 when it isn't.
if (( ! $+commands[eza] )); then
  if [[ $OSTYPE == darwin* ]]; then _ls='ls -G'; else _ls='ls --group-directories-first --color=auto'; fi
  alias l="$_ls -A"
  alias ll="$_ls -lAh"
  alias lt="$_ls -A"      # no tree view without eza
  unset _ls
fi
if (( ! $+commands[code] )); then
  alias zshconfig="${EDITOR:-nano} $ZDOTDIR/.zshrc"
  alias aliasconfig="${EDITOR:-nano} $ZDOTDIR/.aliases"
fi
# `history` is aliased to atuin; fall back to the builtin when atuin isn't installed.
if (( ! $+commands[atuin] )); then unalias history 2>/dev/null || true; fi   # no alias to remove is fine
# `cat` is aliased to bat; fall back to the real cat when bat isn't installed.
if (( ! $+commands[bat] )); then unalias cat 2>/dev/null || true; fi
