# Completion system. Started here, for every machine, so tab completion never
# depends on an optional tool being installed. Later snippets (30-python.zsh, ...)
# only register their own completions with compdef.
# Extra completion functions: drop them in ~/.zfunc.
for _dir in "$HOME/.zfunc" "$HOME/.docker/completions"; do
  [[ -d $_dir ]] && fpath=("$_dir" $fpath)
done
unset _dir
autoload -Uz compinit
compinit -d "${ZDOTDIR:-$HOME/.config/.zsh}/.zcompdump"
zstyle ':completion:*' menu select   # arrow-key menu for ambiguous completions

# _zdot_cached NAME CMD [ARGS...]
# Source the output of CMD (e.g. `uv generate-shell-completion zsh`) from a cache
# file, regenerating it only when it is missing, empty, or older than the CMD
# binary (symlinks resolved, so a Homebrew upgrade counts). Saves the process
# start-up on every new shell.
_zdot_cached() {
  local name=$1; shift
  local dir="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
  local cache="$dir/$name.zsh"
  # Full path of the command, with symlinks resolved (:A). Empty if it isn't installed.
  local bin="${commands[$1]:A}"
  [[ -n $bin ]] || return 0
  # Regenerate if the cache is missing or empty (! -s), or the binary is newer (-nt).
  if [[ ! -s $cache || $bin -nt $cache ]]; then
    mkdir -p "$dir"
    # Write to a temp file and move it into place: NO_CLOBBER would refuse to
    # overwrite with `>`, and another shell must never read a half-written file.
    local tmp
    tmp="$(mktemp "$dir/.$name.XXXXXX")" || return 0
    if "$@" >| "$tmp" 2>/dev/null && [[ -s $tmp ]]; then
      mv -f "$tmp" "$cache"
    else
      rm -f "$tmp"
      return 0
    fi
  fi
  source "$cache"
}
