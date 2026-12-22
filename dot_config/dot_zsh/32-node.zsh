# Node via nvm (installed by Homebrew/Linuxbrew), loaded lazily.
#
# Sourcing nvm.sh costs ~300 ms, so at startup we only put the default Node's
# bin/ on PATH (node, npm, npx and globally installed tools such as amp keep
# working from the first prompt). The real nvm loads the first time you run
# `nvm`, e.g. `nvm use 26`.
typeset -g _zdot_nvm_sh="${HOMEBREW_PREFIX:-/nonexistent}/opt/nvm/nvm.sh"
if [[ -s $_zdot_nvm_sh ]]; then
  export NVM_DIR="$HOME/.config/.nvm"

  # Resolve the `default` alias (e.g. "22" or "v22.22.3") to the highest
  # installed matching version. The dot in "v22.*" stops it matching v220.
  # $(<file) reads the file without starting a process. ${_def#v} drops a leading v.
  # No alias file yet means no Node is installed (a new machine): stay quiet and lazy.
  _def=
  [[ -r $NVM_DIR/alias/default ]] && _def="$(<"$NVM_DIR/alias/default")"
  _def=${_def#v}
  _bin=
  if [[ -n $_def ]]; then
    # Candidate folders, best first: an exact vX.Y.Z, then vX.* sorted highest first.
    # Qualifiers: (N) no error if none match, (/) folders only, (nOn) numeric sort, descending.
    _match=("$NVM_DIR"/versions/node/v${_def}(N/) "$NVM_DIR"/versions/node/v${_def}.*(N/nOn))
    (( $#_match )) && _bin="$_match[1]/bin"
  fi

  if [[ -z $_def || ( -n $_bin && -d $_bin ) ]]; then
    if [[ -n $_bin ]]; then path=("$_bin" $path); fi
    # Stub: on first use it deletes itself, loads the real nvm, and reruns your command.
    nvm() {
      unfunction nvm
      source "$_zdot_nvm_sh"
      local _comp="${_zdot_nvm_sh:h}/etc/bash_completion.d/nvm"
      if [[ -s $_comp ]]; then source "$_comp"; fi
      nvm "$@"
    }
  else
    # Alias is something like "node" or "lts/*" that we can't resolve cheaply:
    # load nvm the slow way rather than guess a version.
    source "$_zdot_nvm_sh"
    _comp="${_zdot_nvm_sh:h}/etc/bash_completion.d/nvm"
    if [[ -s $_comp ]]; then source "$_comp"; fi
  fi
  unset _def _bin _match _comp
fi
