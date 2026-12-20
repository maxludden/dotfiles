# Login-shell setup. zsh reads this file (not ~/.zprofile) because ~/.zshenv
# sets ZDOTDIR. It runs after /etc/zprofile (macOS path_helper) and before
# .zshrc, so 00-path.zsh can still put personal bins in front.
#
# Installers that append to ~/.zprofile (Docker Desktop, swiftly, ...) won't be
# picked up: move anything they add here.

# Docker Desktop CLI tools
if [[ -d $HOME/.docker/bin ]]; then path+=("$HOME/.docker/bin"); fi

# swiftly (Swift toolchain manager)
if [[ -r $HOME/.swiftly/env.sh ]]; then source "$HOME/.swiftly/env.sh"; fi
