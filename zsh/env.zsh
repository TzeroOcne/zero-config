export WIN_HOST=/c/Windows/System32/drivers/etc/hosts
export EDITOR=nvim

# go install target. Stop mise's go plugin from rewriting GOBIN to the active
# Go version's own bin dir; ~/go/bin is also Go's $GOPATH/bin default.
export MISE_GO_SET_GOBIN=false
export GOBIN="$(cygpath -m "$HOME/go/bin" 2>/dev/null || print -r -- "$HOME/go/bin")"

# Ignore .cmd and .bat extensions in Git Bash / Zsh
# export PATHEXT=".EXE"
