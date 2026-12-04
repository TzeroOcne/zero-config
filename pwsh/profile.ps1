$ESC=[char]27

$CONFIG_ROOT = Join-Path $PSScriptRoot ".."
. (Join-Path $PSScriptRoot "env.ps1")
$env:MISE_CONFIG_DIR="$CONFIG_ROOT/mise"

$env:PATH += ";$env:LOCALAPPDATA\Microsoft\WinGet\Links"
$env:PATH += ";$env:LOCALAPPDATA\Programs\oh-my-posh\bin"
$env:PATH += ";C:\Program Files\gs\gs10.06.0\bin"

# go install target (GOBIN from env.ps1); guard against duplicates on re-source
$goBin = Join-Path $env:USERPROFILE "go\bin"
$pathEntries = @($env:PATH -split ';' | Where-Object { $_ })
if ($pathEntries -notcontains $goBin) {
  $env:PATH = "$goBin;" + ($pathEntries -join ';')
}

# default-prompt and prompt overridden by oh-my-posh init below
#function default-prompt
#{
#  "PS $($executionContext.SessionState.Path.CurrentLocation)$('>' * ($nestedPromptLevel + 1)) "
#  # .Link
#  # https://go.microsoft.com/fwlink/?LinkID=225750
#  # .ExternalHelp System.Management.Automation.dll-help.xml
#}
#
#function prompt
#{
#  $IN_GIT=$(git rev-parse --is-inside-work-tree)
#  $GIT_BRANCH=""
#  if ($IN_GIT)
#  {
#    $GIT_BRANCH="($ESC[92m$((git branch --show-current).TrimStart("* "))$ESC[0m)"
#  }
#  "$env:CONDA_PROMPT_MODIFIER
#PS $ESC[96m$($executionContext.SessionState.Path.CurrentLocation)$ESC[0m $GIT_BRANCH
#> "
#}

function inkscape {
    & "C:\Program Files\Inkscape\bin\inkscape.com" @args
}

$ColorScheme = @{
  Operator = $PSStyle.Foreground.FromRgb(0xdfdf6f)
  Parameter = $PSStyle.Foreground.FromRgb(0xffff8f)
}

Set-PSReadLineOption -Colors $ColorScheme

# Import-Module posh-git  # git status handled by oh-my-posh
Import-Module PSFzf
Import-Module "$env:ChocolateyInstall\helpers\chocolateyInstaller.psm1" -Force

# https://dev.to/ofhouse/add-a-bash-like-autocomplete-to-your-powershell-4257
# Shows navigable menu of all options when hitting Tab
Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete

# Autocompletion for arrow keys
Set-PSReadlineKeyHandler -Key UpArrow -Function HistorySearchBackward
Set-PSReadlineKeyHandler -Key DownArrow -Function HistorySearchForward

Set-PsFzfOption -TabExpansion

# replace 'Ctrl+t' and 'Ctrl+r' with your preferred bindings:
Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r'

# Ctrl+D on empty line → exit (like bash); on non-empty line → delete char
Set-PSReadLineKeyHandler -Key Ctrl+d -ScriptBlock {
    $line = $null
    $cursor = $null
    [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)
    if ($line.Length -eq 0) {
        [Environment]::Exit(0)
    }
    [Microsoft.PowerShell.PSConsoleReadLine]::DeleteChar()
}

oh-my-posh init pwsh --config "$CONFIG_ROOT\zero.omp.toml"|Invoke-Expression

Invoke-Expression (& { (zoxide init powershell --cmd cd| Out-String) })

(&mise activate pwsh) | Out-String | Invoke-Expression

# mise rewrites GOBIN on every prompt; restore ours after its hook has run so
# `go env GOBIN` and go installs keep pointing at ~/go/bin.
$global:_zeroMisePrompt = if ($global:_zeroMisePrompt) { $global:_zeroMisePrompt } else { $function:prompt }
function global:prompt {
    & $global:_zeroMisePrompt
    $env:GOBIN = Join-Path $env:USERPROFILE "go\bin"
}

function claude {
    $previousEditor = $env:EDITOR
    $env:EDITOR = "neovide"
    try {
        & (Get-Command claude -CommandType Application).Source @args
    }
    finally {
        $env:EDITOR = $previousEditor
    }
}
