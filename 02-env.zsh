# Environment variables. Runs after the instant prompt (00-p10k-instant.zsh), so nothing here may print or read input.
export MANPAGER='less -R'   # -R passes colours only; -r passes every control char

if [[ -z $EDITOR ]]; then
  if (( $+commands[code] )); then export EDITOR='code --wait'; else export EDITOR=vi; fi
fi
export GPG_TTY=$TTY   # $TTY, not $(tty): the instant prompt redirects stdin

# Colours for ls/eza/fd/ripgrep-style tools
if (( $+commands[vivid] )); then export LS_COLORS="$(vivid generate molokai)"; fi

# macOS only: iCloud Drive folders and iTerm2
if [[ $OSTYPE == darwin* ]]; then
  export ICLOUD_DIR="$HOME/Library/Mobile Documents/com~apple~CloudDocs"
  export CREATIVE_DIR="$ICLOUD_DIR/Creative"
  export BOOKS="$ICLOUD_DIR/books"
  export LOGO_DIR="$CREATIVE_DIR/Icons & Logos"
  export ITERM2_SQUELCH_MARK=1
  export DEV_DIR="$HOME/dev"
  export PY_DIR="$DEV_DIR/py"
  export XCODE_DIR="$DEV_DIR/xcode"
  export ST_A_DIR="$XCODE_DIR/StorytellerAlign"
  export ST_BUILD_DIR="$ST_A_DIR/build"
  export ST_A_APP="$ST_BUILD_DIR/StorytellerAlign.app"
fi
