# 1Password CLI
# macOS: the service-account token lives in the login Keychain, never on disk in plaintext.
# Update with: security add-generic-password -U -a "$USER" -s op-service-account-token -w
#
# The token is read from the Keychain each time `op` runs and passed only to that
# one command, so it is never exported to the shell or to other programs.
# (Scripts that run `op` as a separate process won't see it; source them instead,
# or prefix the call: OP_SERVICE_ACCOUNT_TOKEN="$(_op_token)" op ...)
if (( $+commands[op] )); then
  if [[ $OSTYPE == darwin* ]] && (( $+commands[security] )); then
    # Print the service-account token, or nothing if it isn't in the Keychain.
    _op_token() {
      security find-generic-password -a "$USER" -s op-service-account-token -w 2>/dev/null
    }
    op() {
      local token
      if [[ -z $OP_SERVICE_ACCOUNT_TOKEN ]] && token="$(_op_token)" && [[ -n $token ]]; then
        # Set for this one command only. `command op` runs the real op, not this function.
        if [[ $1 == read ]]; then
          # Service accounts can't see Personal/Private vaults: if the token can't read
          # it, ask the 1Password app instead (Touch ID).
          OP_SERVICE_ACCOUNT_TOKEN=$token command op "$@" 2>/dev/null || command op "$@"
        else
          OP_SERVICE_ACCOUNT_TOKEN=$token command op "$@"
        fi
      else
        command op "$@"
      fi
    }
  fi
  _zdot_cached op-completion op completion zsh   # see 25-completion.zsh
fi
