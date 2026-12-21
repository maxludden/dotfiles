#!/usr/bin/env bash
# dotsync against a local bare repo standing in for GitHub.
# shellcheck source-path=SCRIPTDIR source=lib.sh
. "$(dirname "$0")/lib.sh"
work="$(mktemp -d)"
git clone -q --bare "$REPO" "$work/remote.git"
# CI checks out a detached commit: give the stand-in GitHub a real branch to track.
git -C "$work/remote.git" update-ref refs/heads/ci "$(git -C "$REPO" rev-parse HEAD)"
git -C "$work/remote.git" symbolic-ref HEAD refs/heads/ci
git clone -q "$work/remote.git" "$work/other"
new_home "$work/remote.git"
chezmoi apply --exclude=scripts --no-tty </dev/null >/dev/null
export PATH="$HOME/.local/bin:$PATH"
state="$HOME/.local/state/dotsync"
G() { git -c user.name=ci -c user.email=ci@example.com -c commit.gpgsign=false "$@"; }
remote_change() { (cd "$work/other" && echo "# $1" >>dot_config/dot_zsh/10-aliases.zsh && G commit -qam "$1" && git push -q); }
aliases="$HOME/.config/.zsh/10-aliases.zsh"

echo "dotsync"
dotsync >/dev/null || true
check "first run records a success" test -s "$state/last-success"

remote_change r1
dotsync --scheduled
check "pulls and applies a new commit" grep -qx '# r1' "$aliases"
check "reports what it pulled" grep -q 'pulled 1 commit' "$state/last-result"

echo '# mine' >>"$HOME/.config/.zsh/01-options.zsh"
remote_change r2
dotsync --scheduled
check "keeps a file edited here" grep -qx '# mine' "$HOME/.config/.zsh/01-options.zsh"
check "still applies other files" grep -qx '# r2' "$aliases"
check "remembers the edited file" grep -q '01-options.zsh' "$state/local-edits"

echo $(( $(date +%s) - 9 * 86400 )) >"$state/edits-since"
check "--check fails on a week-old edit" sh -c '! dotsync --check'
check "--check names the file" sh -c 'dotsync --check | grep -q 01-options.zsh'

echo x >>"$HOME/.local/share/chezmoi/README.md"
remote_change r3
dotsync --scheduled
check "uncommitted source changes stop the pull" grep -q 'not pulled' "$state/last-result"
check "...and r3 is not applied" sh -c "! grep -qx '# r3' '$aliases'"
git -C "$HOME/.local/share/chezmoi" checkout -q README.md

mv "$work/remote.git" "$work/gone.git"
dotsync --scheduled
check "offline: records the failure" test -s "$state/failing-since"
mv "$work/gone.git" "$work/remote.git"
dotsync --scheduled
check "back online: failure cleared" test ! -e "$state/failing-since"
check "back online: r3 applied" grep -qx '# r3' "$aliases"
finish
