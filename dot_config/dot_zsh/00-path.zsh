# PATH setup: Homebrew, then keg-only formulae, then personal bins in front of both.
# Runs before every other snippet except the instant prompt, since they look up commands.
#
# -U: $path (the array tied to $PATH) keeps only the first copy of each entry.
typeset -U path
# Homebrew (macOS) / Linuxbrew (Ubuntu, WSL2): sets PATH, HOMEBREW_PREFIX, MANPATH, ...
for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew "$HOME/.linuxbrew/bin/brew"; do
  if [[ -x $_brew ]]; then eval "$($_brew shellenv)"; break; fi
done
unset _brew

# Keg-only Homebrew formulae: put their bin/ on PATH.
# Build flags are not exported globally (every compile would link against the
# keg). For a build that needs them, set them for that command or project:
#   LDFLAGS="-L$(brew --prefix ffmpeg-full)/lib" CPPFLAGS="-I$(brew --prefix ffmpeg-full)/include" ...
for _keg in ffmpeg-full; do
  _prefix="${HOMEBREW_PREFIX:-/nonexistent}/opt/$_keg"
  [[ -d $_prefix ]] || continue
  path=("$_prefix/bin" $path)
done
unset _keg _prefix

# Personal bins go in front of Homebrew, so they are added after it.
# (uv installs its tools into ~/.local/bin; opt/uv/bin only exists on macOS.)
# ~/.atuin/bin is here, not in 50-atuin.zsh, because 15-aliases-fallback.zsh
# needs to know whether atuin is installed.
# (N) after an entry drops it when that folder doesn't exist.
path=("$HOME/.atuin/bin"(N) "$HOME/.local/bin" "${HOMEBREW_PREFIX:-/nonexistent}/opt/uv/bin"(N) "$HOME/dev/scripts" $path)
