#!/usr/bin/env bash
# Shared helpers for the CI tests: a throwaway $HOME with this repo applied to it.
set -euo pipefail
# shellcheck disable=SC2034  # used by the scripts that source this file
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
pass=0; fail=0
ok()   { printf '  \033[32m✓\033[0m %s\n' "$1"; pass=$((pass + 1)); }
bad()  { printf '  \033[31m✗\033[0m %s\n' "$1"; fail=$((fail + 1)); }
check() { local name=$1; shift; if "$@" >/dev/null 2>&1; then ok "$name"; else bad "$name"; fi; }
finish() { printf '\n%d passed, %d failed\n' "$pass" "$fail"; [ "$fail" -eq 0 ]; }

# new_home <git-url>: fresh $HOME whose chezmoi source is a clone of <git-url> (committed
# state only), initialised without prompts.
new_home() {
  export HOME; HOME="$(mktemp -d)"
  unset XDG_STATE_HOME XDG_CONFIG_HOME XDG_CACHE_HOME ZDOTDIR
  git clone -q "$1" "$HOME/.local/share/chezmoi"
  chezmoi init --no-tty --promptDefaults \
    --promptString "Your git email address=ci@example.com" \
    --promptBool "Make zsh your login shell=false" </dev/null >/dev/null
}
