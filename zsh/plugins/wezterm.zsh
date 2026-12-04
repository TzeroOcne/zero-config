# WezTerm exports the directory of the binary that loaded its config
# (wezterm/init.lua: WEZTERM_EXE_DIR = wezterm.executable_dir, a Windows path).
# Put it first on PATH when it isn't already there, so `wezterm` resolves to the
# build in use: the Program Files install or a nightly under ~/Programs/wezterm.

_wezterm_prepend_exe_dir() {
  [[ -n "$WEZTERM_EXE_DIR" ]] || return 0

  local dir="$WEZTERM_EXE_DIR"
  if command -v cygpath >/dev/null 2>&1; then
    dir="$(cygpath -u "$dir")"          # Git Bash / MSYS
  elif command -v wslpath >/dev/null 2>&1; then
    dir="$(wslpath -u "$dir")"          # WSL
  fi
  dir="${dir%/}"
  [[ -d "$dir" ]] || return 0

  # already on PATH? case-insensitive, trailing-slash tolerant
  local seg
  for seg in "${path[@]}"; do
    [[ "${${seg%/}:l}" == "${dir:l}" ]] && return 0
  done

  path=("$dir" "${path[@]}")
}

_wezterm_prepend_exe_dir
