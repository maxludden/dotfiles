#!/usr/bin/env bash
# Apply the repo into a throwaway home, then lint what it produced.
# shellcheck source-path=SCRIPTDIR source=lib.sh
. "$(dirname "$0")/lib.sh"
new_home "$REPO"
echo "chezmoi apply ($(uname -s))"
check "apply succeeds (scripts excluded)" chezmoi apply --exclude=scripts --no-tty
# shellcheck disable=SC2016  # the literal text in the file
check ".zshenv sets ZDOTDIR" grep -q 'ZDOTDIR="$HOME/.config/.zsh"' "$HOME/.zshenv"
check "README is not deployed" test ! -e "$HOME/README.md"
check "dotsync is installed and executable" test -x "$HOME/.local/bin/dotsync"
case "$(uname -s)" in
  Darwin) check "launchd job deployed" test -f "$HOME/Library/LaunchAgents/com.maxludden.dotsync.plist"
          check "launchd job is a valid plist" plutil -lint "$HOME/Library/LaunchAgents/com.maxludden.dotsync.plist"
          check "no systemd units on macOS" test ! -e "$HOME/.config/systemd" ;;
  Linux)  check "systemd timer deployed" test -f "$HOME/.config/systemd/user/dotsync.timer"
          check "no launchd job on Linux" test ! -e "$HOME/Library"
          check "no iTerm2 helpers on Linux" test ! -e "$HOME/.config/.zsh/.iterm2" ;;
esac
check "git config renders SSH signing" sh -c "git config -f '$HOME/.config/git/config' gpg.format | grep -qx ssh"

echo "scripts"
out="$(mktemp -d)"
for t in "$REPO"/.chezmoiscripts/*.tmpl; do
  n="$(basename "$t" .tmpl)"
  chezmoi execute-template <"$t" >"$out/$n"
  if [ -s "$out/$n" ]; then check "shellcheck $n" shellcheck "$out/$n"; else ok "$n renders empty here"; fi
done
check "shellcheck dotsync" shellcheck "$HOME/.local/bin/dotsync"

echo "zsh"
for f in "$HOME"/.config/.zsh/*.zsh "$HOME/.config/.zsh/.zshrc" "$HOME/.config/.zsh/.zprofile" "$HOME/.zshenv"; do
  check "zsh -n ${f#"$HOME"/}" zsh -n "$f"
done
err="$(mktemp)"
if zsh -i -c 'exit 0' </dev/null >/dev/null 2>"$err" && ! grep -q 'zdot:' "$err"; then
  ok "interactive zsh starts cleanly"
else
  bad "interactive zsh starts cleanly"; sed 's/^/    /' "$err"
fi

echo "nvm (32-node.zsh)"
# A stand-in Homebrew nvm: sourcing it defines nvm and records that the slow path ran.
fakebrew="$(mktemp -d)"; mkdir -p "$fakebrew/opt/nvm"
printf 'nvm() { :; }\ntouch "$NVM_DIR/.sourced"\n' >"$fakebrew/opt/nvm/nvm.sh"
nvmdir="$HOME/.config/.nvm"; rm -rf "$nvmdir"; mkdir -p "$nvmdir"
zsh_node() { HOMEBREW_PREFIX="$fakebrew" zsh -c 'source ~/.config/.zsh/32-node.zsh; print -r -- "$path[1]"' 2>"$err"; }

first="$(zsh_node)"
if [ ! -s "$err" ]; then ok "no Node installed: starts silently"; else bad "no Node installed: starts silently"; sed 's/^/    /' "$err"; fi
check "no Node installed: nvm stays lazy" test ! -e "$nvmdir/.sourced"

mkdir -p "$nvmdir/alias" "$nvmdir/versions/node/v22.9.0/bin" "$nvmdir/versions/node/v22.10.1/bin"
echo 22 >"$nvmdir/alias/default"; rm -f "$nvmdir/.sourced"
first="$(zsh_node)"
check "default 22 puts v22.10.1 on PATH" test "$first" = "$nvmdir/versions/node/v22.10.1/bin"
check "default 22: nvm stays lazy" test ! -e "$nvmdir/.sourced"
rm -rf "$fakebrew"
finish
