# PATH setup
typeset -U path
path=("$HOME/.local/bin" "$HOME/dev/scripts" $path)
# Homebrew (macOS) / Linuxbrew (Ubuntu, WSL2): sets PATH, HOMEBREW_PREFIX, MANPATH, ...
for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew "$HOME/.linuxbrew/bin/brew"; do
  if [[ -x $_brew ]]; then eval "$($_brew shellenv)"; break; fi
done
unset _brew
