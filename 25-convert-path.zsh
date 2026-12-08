# convert-path: Windows path -> POSIX path (e.g. convert-path 'C:\Users\max' -> /mnt/c/Users/max)
# Also converts pasted Windows paths automatically, and Alt-W converts the path at the cursor.
# `convert-path-paste off` disables paste conversion for this shell; `convert-path --help` for more.
[[ -r ~/dev/scripts/convert-path/convert-path.zsh ]] && source ~/dev/scripts/convert-path/convert-path.zsh
