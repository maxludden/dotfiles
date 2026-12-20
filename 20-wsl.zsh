# WSL2 helpers (skipped on macOS and native Linux, where `open` and `op` are real commands)
if [[ -n $WSL_DISTRO_NAME || -r /proc/sys/fs/binfmt_misc/WSLInterop ]]; then
  alias open="explorer.exe"
  # alias op='op.exe'   # 1Password CLI from the Windows side
fi
