# Environment variables that don't depend on pwsh init (modules, tools, etc.)
# Put vars that need PSFzf, zoxide, oh-my-posh, or other modules in profile.ps1 instead.
$env:EDITOR = "nvim"

# WezTerm exports the directory of the running binary (wezterm/init.lua sets
# WEZTERM_EXE_DIR from wezterm.executable_dir). Put it first when it isn't
# already there, so `wezterm` resolves to the build in use: the Program Files
# install or a nightly unpacked under ~/Programs/wezterm.
if ($env:WEZTERM_EXE_DIR) {
  $weztermExeDir = $env:WEZTERM_EXE_DIR.TrimEnd('\')
  if (Test-Path -LiteralPath $weztermExeDir -PathType Container) {
    $entries = @($env:PATH -split ';' | Where-Object { $_ })
    # -notcontains is case-insensitive for strings: matches Windows semantics
    if ($entries -notcontains $weztermExeDir) {
      $env:PATH = "$weztermExeDir;" + ($entries -join ';')
    }
  }
}
