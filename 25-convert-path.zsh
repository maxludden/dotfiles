# convert-path: Windows path -> POSIX path (e.g. convert-path 'C:\Users\max' -> /mnt/c/Users/max).
# Also converts pasted Windows paths automatically, and Alt-W converts the path at the cursor.
# `convert-path-paste off` disables paste conversion for this shell; `convert-path --help` for more.
# WSL only (same check as 20-wsl.zsh), and only when the script is installed.
if [[ -n $WSL_DISTRO_NAME || -r /proc/sys/fs/binfmt_misc/WSLInterop ]] &&
   [[ -r ~/dev/scripts/convert-path/convert-path.zsh ]]; then
  source ~/dev/scripts/convert-path/convert-path.zsh
fi
