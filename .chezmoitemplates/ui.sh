# ---------------------------------------------------------------------------
#  Shared terminal UI for chezmoi run scripts (bash 3.2 safe).
#  Pulled into each script with chezmoi's `template "ui.sh" .` call. gum draws the header
#  and spinners when it is installed and the output is a terminal; otherwise the
#  same plain ANSI look as bootstrap.sh. NO_COLOR and non-terminals get plain text.
#
#    ui_header "<title>" "<why>"      boxed section header
#    ui_ok / ui_skip / ui_warn "<msg>" one result line
#    ui_run "<label>" cmd...          run cmd with a spinner, output to $UI_LOG
#    ui_note "<msg>"                  dim info line
# ---------------------------------------------------------------------------
UI_LOG="${TMPDIR:-/tmp}/chezmoi-scripts.log"
if [ -t 1 ] && [ "${TERM:-dumb}" != dumb ] && [ -z "${NO_COLOR:-}" ]; then
  UI_B=$'\033[1m'; UI_D=$'\033[2m'; UI_R=$'\033[0m'
  UI_G=$'\033[32m'; UI_Y=$'\033[33m'; UI_M=$'\033[35m'; UI_C=$'\033[36m'; UI_RED=$'\033[31m'
  UI_TTY=1
else
  UI_B=""; UI_D=""; UI_R=""; UI_G=""; UI_Y=""; UI_M=""; UI_C=""; UI_RED=""; UI_TTY=0
fi
ui_has() { command -v "$1" >/dev/null 2>&1; }
ui_gum() { [ "$UI_TTY" -eq 1 ] && ui_has gum; }

ui_header() {
  if ui_gum; then
    gum style --border rounded --border-foreground 212 --foreground 212 --bold --padding "0 2" --margin "1 0 0 0" "$1"
  else
    printf '\n%s%s── %s ──%s\n' "$UI_B" "$UI_M" "$1" "$UI_R"
  fi
  if [ -n "${2:-}" ]; then printf '%s%s%s\n' "$UI_D" "$2" "$UI_R"; fi
}
ui_ok()   { printf '  %s✓%s %s\n' "$UI_G" "$UI_R" "$1"; }
ui_skip() { printf '  %s• %s%s\n' "$UI_D" "$1" "$UI_R"; }
ui_warn() { printf '  %s!%s %s\n' "$UI_Y" "$UI_R" "$1"; }
ui_note() { printf '    %s%s%s\n' "$UI_D" "$1" "$UI_R"; }

# ui_run <label> <command...>: output goes to $UI_LOG; a failure prints the log tail and returns 1.
ui_run() {
  local label=$1 rc=0 started=$SECONDS
  shift
  printf '\n### %s\n' "$label" >>"$UI_LOG"
  if ui_gum; then
    # gum runs a program, not a shell function: hand functions to a child bash (export -f).
    if [ "$(type -t "$1")" = function ]; then
      # shellcheck disable=SC2163  # exports the function named in $1
      export -f "$1"
      gum spin --spinner dot --title " $label" -- bash -c '"$@"' _ "$@" >>"$UI_LOG" 2>&1 </dev/null || rc=$?
    else
      gum spin --spinner dot --title " $label" -- "$@" >>"$UI_LOG" 2>&1 </dev/null || rc=$?
    fi
  else
    if [ "$UI_TTY" -eq 1 ]; then printf '  %s…%s %s' "$UI_C" "$UI_R" "$label"; else printf '  … %s\n' "$label"; fi
    "$@" >>"$UI_LOG" 2>&1 </dev/null || rc=$?
    if [ "$UI_TTY" -eq 1 ]; then printf '\r\033[K'; fi
  fi
  if [ "$rc" -eq 0 ]; then
    ui_ok "$label $UI_D($(( SECONDS - started ))s)$UI_R"
  else
    printf '  %s✗%s %s %s(exit %d; last lines of %s)%s\n' "$UI_RED" "$UI_R" "$label" "$UI_D" "$rc" "$UI_LOG" "$UI_R"
    tail -n 10 "$UI_LOG" | sed 's/^/      /'
    return 1
  fi
}

# True when sudo works without asking (cached, or NOPASSWD), or we can ask on a terminal.
# Unattended runs (the weekly sync) skip root-only work instead of hanging on a prompt.
ui_can_sudo() {
  [ "$(id -u)" -eq 0 ] && return 0
  sudo -n true 2>/dev/null && return 0
  [ -t 0 ] && sudo -v
}
