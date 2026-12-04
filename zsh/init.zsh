ZSH_CONFIG_ROOT="${0:A:h}"
CONFIG_ROOT="$ZSH_CONFIG_ROOT/.."

# Setup local app data
# WSL
if command -v wslpath >/dev/null 2>&1; then
    export LOCALAPPDATA="$(wslpath "$(cmd.exe /c 'echo %LOCALAPPDATA%' 2>/dev/null | tr -d '\r')")"
# Git bash
elif command -v cygpath >/dev/null 2>&1; then
    export LOCALAPPDATA="$(cygpath "$LOCALAPPDATA")"
    CONFIG_ROOT="$(cygpath -am "$CONFIG_ROOT")"
fi

export MISE_CONFIG_DIR="$CONFIG_ROOT/mise"

PRE_PATH="$LOCALAPPDATA/mise/command-wrappers/bin:$HOME/bin"
PRE_PATH="$PRE_PATH:$LOCALAPPDATA/mise/shims"
PRE_PATH="$PRE_PATH:$LOCALAPPDATA/Microsoft/WinGet/Links"
PRE_PATH="$PRE_PATH:$LOCALAPPDATA/pnpm"
export PATH="$PRE_PATH:$PATH"
# export PATH="$PATH:$LOCALAPPDATA/Microsoft/WinGet/Links"
export PATH="$PATH:$LOCALAPPDATA/Programs/oh-my-posh/bin"
export PATH="$PATH:$HOME/Path"

# go install target (GOBIN); typeset -U keeps path free of duplicates on re-source
typeset -U path
[ ! -d "$HOME/go/bin" ] && mkdir -p "$HOME/go/bin"
path=("$HOME/go/bin" $path)

for file in "$ZSH_CONFIG_ROOT/plugins"/*.zsh; do
  [ -f "$file" ] && source "$file"
done

[ ! -d ~/.config/zsh/history ] && mkdir -p ~/.config/zsh/history
HISTFILE=~/.config/zsh/history/.zsh_history

source $ZSH_CONFIG_ROOT/alias.zsh
[ -f "$ZSH_CONFIG_ROOT/env.zsh" ] && source "$ZSH_CONFIG_ROOT/env.zsh"
[ -f "$ZSH_CONFIG_ROOT/scripts/clip.zsh" ] && source "$ZSH_CONFIG_ROOT/scripts/clip.zsh"

# Function to bind arrow keys outside of menuselect
bindArrowKeys() {
    bindkey "^[[A" up-line-or-search
    bindkey "^[[B" down-line-or-search
}

# Function to unbind arrow keys when in menuselect
unbindArrowKeys() {
    bindkey "^[[A" undefined
    bindkey "^[[B" undefined
}

# Hook to unbind arrow keys when entering menuselect
zle-line-init() {
    if [[ $WIDGET = menuselect || $BUFFER = python* ]]; then
        unbindArrowKeys
    else
        bindArrowKeys
    fi
}

# Hook to rebind arrow keys when leaving menuselect
zle-line-finish() {
    if [[ $WIDGET = menuselect ]]; then
        bindArrowKeys
    else
        unbindArrowKeys
    fi
}

zle -N zle-line-init
zle -N zle-line-finish

eval "$(oh-my-posh init zsh --config $CONFIG_ROOT/zero.omp.toml)"

# Set up fzf key bindings and fuzzy completion
eval "$(fzf --zsh)"

eval "$(zoxide init zsh --cmd cd)"
# zoxide __zoxide_pwd has a bug with cygpath: it passes the literal string
# "\builtin pwd -L" instead of executing it. Override with the correct form.
if command -v cygpath >/dev/null 2>&1; then
    # Git Bash
    function __zoxide_pwd() {
        \command cygpath -w "$(\builtin pwd -L)"
    }
fi

if [[ "$OS" == "Windows_NT" && "$TERM_PROGRAM" == "WezTerm" ]]; then
  source "$ZSH_CONFIG_ROOT/integration/wezterm/windows-bash-osc.sh"
fi

# Set up zellij
# eval "$(zellij setup --generate-auto-start zsh | tr -d '\r')"

# Bind arrow keys when starting the shell
bindArrowKeys

bindkey              '^I' menu-select
bindkey "$terminfo[kcbt]" menu-select

bindkey -M menuselect              '^I'         menu-complete
bindkey -M menuselect "$terminfo[kcbt]" reverse-menu-complete

activateBanner

export PATH="$ZSH_CONFIG_ROOT/scripts:$PATH"

fpath=($ZSH_CONFIG_ROOT/completions $fpath)

autoload -Uz compinit
if [[ "$(uname -r)" == *microsoft* ]]; then
    compinit -i
else
    compinit
fi

# zmodload zsh/complist
#
# # menu select
# zstyle ':completion:*' menu select
#
# bindkey '^I' menu-select
# bindkey "$terminfo[kcbt]" reverse-menu-select
#
# bindkey -M menuselect '^I' menu-complete
# bindkey -M menuselect "$terminfo[kcbt]" reverse-menu-complete

# Fix Start Path
if [[ "$(pwd)" =~ ${HOME}$ ]]; then
  cd
fi
