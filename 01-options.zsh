# Shell options and the builtin history settings (atuin, in 50-atuin.zsh, is the main history).
setopt AUTO_CD            # typing a directory (or a '...' alias that expands to one) cd's into it
setopt NO_CLOBBER         # `>` won't overwrite an existing file; use `>!` to force
setopt SUN_KEYBOARD_HACK  # ignore a trailing unmatched backquote
setopt HIST_VERIFY        # show a history-expanded command before running it
# add-zsh-hook lets snippets and plugins add precmd/chpwd hooks without replacing each other's.
autoload -U add-zsh-hook

# History (atuin is the main history layer; this is the builtin fallback)
HISTSIZE=10000
SAVEHIST=20000
HISTFILE=~/.zsh_history
