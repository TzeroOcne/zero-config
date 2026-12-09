# zero-config — Agent Guide

Cross-shell configuration for Windows. Zsh (via Git Bash or WSL) and PowerShell 7 share a single set of tools, environment variables, and editor defaults; WezTerm is the terminal, mise pins tool versions, and oh-my-posh renders both prompts.

This file serves as the **primary high-level guide** for AI agents and developers. Detailed subsystem specifications are modularized under the `docs/` folder and indexed in `docs/index.md`.

---

## Documentation Map

For deep dives into specific subsystems, refer to the documentation in `docs/`:

| Subsystem | Documentation File | Topics Covered |
|-----------|--------------------|----------------|
| **Documentation Index** | `docs/index.md` | Full mapping of files and directories to documentation. |
| **SSH Agents & Keys** | `docs/ssh.md` | Named `ssh-agent` lifecycle, key discovery under `~/.ssh`, the `ssh-agent-load` key picker. |
| **Claude Teams via mise** | `docs/agent-teams-mise.md` | `claude` as a mise tool, per-repo `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` flag, editor override. |
| **Shell Startup (zsh)** | `— (planned)` | `zsh/init.zsh` ordering, `PATH` composition, completions. |
| **PowerShell** | `— (planned)` | `pwsh/profile.ps1`, `pwsh/env.ps1`, `pwsh/bootstrap.ps1`. |
| **WezTerm** | `— (planned)` | `wezterm/init.lua`, workspaces, sessions, key table. |
| **mise Toolchain** | `— (planned)` | `mise/config.toml` pins, shims, `[env]` file loading. |
| **Prompt (oh-my-posh)** | `— (planned)` | `zero.omp.toml`, `zero.omp.yaml`. |

---

## Directory Structure

```
├── zsh/                        # Zsh config (Git Bash / WSL)
│   ├── init.zsh                # Entry point: LOCALAPPDATA, PATH, plugin loop, prompt, completions
│   ├── alias.zsh               # Global aliases (nvim variants, lazygit, els*, snippet loader)
│   ├── env.zsh                 # EDITOR, WIN_HOST, GOBIN, MISE_GO_SET_GOBIN
│   ├── plugins/*.zsh           # Auto-sourced by the init loop, one file per domain
│   │   ├── banner.zsh          # ASCII done/error banners (activateBanner, bannerDone, bannerError)
│   │   ├── claude.zsh          # claude() sets EDITOR=neovide, then calls command claude
│   │   ├── copilot.zsh         # nvcop: per-directory Copilot session resume via ~/.cache/copilot
│   │   ├── crush.zsh           # nvcrs / cls / crm: Crush sessions bound to the current directory
│   │   ├── git.zsh             # gpick: add/modify/delete filtered git file picker
│   │   ├── obsidian.zsh        # obsc: Obsidian vault command dispatcher
│   │   ├── opencode.zsh        # nvopc / ocls / ocrm with ~/.cache/opencode session mapping
│   │   ├── ssh.zsh             # Named ssh-agent management + private-key picker
│   │   ├── supabase.zsh        # Named Supabase profiles (token env files) + supabase() wrapper
│   │   └── wezterm.zsh         # Prepends WEZTERM_EXE_DIR to PATH at source time
│   ├── scripts/*.zsh           # clip, els, els-cli, els-env (aliased or sourced explicitly)
│   ├── completions/            # Extra completions: _obsc, _process-compose
│   └── integration/wezterm/    # windows-bash-osc.sh (OSC prompt markers for WezTerm)
├── pwsh/                       # PowerShell 7 counterparts
│   ├── profile.ps1             # Entry point: env.ps1, PATH, PSReadLine, PSFzf, modules
│   ├── env.ps1                 # EDITOR, GOBIN, MISE_GO_SET_GOBIN, WEZTERM_EXE_DIR PATH fix
│   └── bootstrap.ps1           # One-time bootstrap
├── wezterm/init.lua            # WezTerm config: Tokyo Night, opacity, key table, workspaces
├── mise/config.toml            # Pinned tool versions; loads ~/.config/zsh/.env as [env]
├── ahk/Snippets.ahk            # AutoHotkey snippet hotstrings (load-snippet)
├── deno/nnry.ts                # Empty placeholder; deno.json holds the task/import config
├── deno.json                   # Deno task/import config
├── zero.omp.toml               # oh-my-posh theme consumed by zsh/init.zsh
├── zero.omp.yaml               # oh-my-posh theme (YAML form, palette-based)
├── docs/                       # Modular documentation mapped by docs/index.md
├── README.md
└── AGENTS.md
```

---

## Core Architecture & Flow

```
zsh/init.zsh
  ├─ LOCALAPPDATA resolution: wslpath (WSL) │ cygpath (Git Bash), CONFIG_ROOT normalised
  ├─ MISE_CONFIG_DIR = <repo>/mise
  ├─ PATH composition: mise command-wrappers → ~/bin → mise shims → WinGet Links →
  │   pnpm → existing PATH → oh-my-posh/bin → ~/Path → ~/go/bin prepended
  ├─ for file in zsh/plugins/*.zsh: source          # plugin auto-load loop
  ├─ HISTFILE = ~/.config/zsh/history/.zsh_history
  ├─ alias.zsh, env.zsh, scripts/clip.zsh
  ├─ zle-line-init / zle-line-finish (arrow-key handling around menu-select)
  ├─ oh-my-posh init zsh --config <repo>/zero.omp.toml
  ├─ fzf --zsh, zoxide init zsh --cmd cd (+ cygpath __zoxide_pwd override)
  ├─ WezTerm OSC integration (Windows_NT && TERM_PROGRAM=WezTerm)
  ├─ activateBanner, scripts on PATH, fpath += completions
  └─ compinit (compinit -i under WSL)
```

PowerShell follows the same sequence in `pwsh/profile.ps1`: dot-source `pwsh/env.ps1`, set `MISE_CONFIG_DIR`, extend `PATH` (WinGet Links, oh-my-posh, Ghostscript, `~/go/bin`), import `PSFzf` and Chocolatey helpers, then configure `PSReadLine` (colour scheme, `MenuComplete` on Tab, history-search on arrows) and initialize oh-my-posh.

---

## Shell Parity

| Concern | zsh | PowerShell |
|---------|-----|------------|
| Entry point | `zsh/init.zsh` | `pwsh/profile.ps1` |
| Env vars | `zsh/env.zsh` | `pwsh/env.ps1` |
| EDITOR | `EDITOR=nvim` (overridden to `neovide` by `claude()`) | `$env:EDITOR = "nvim"` (same override in `function claude`) |
| Go bin | `GOBIN` = `~/go/bin`, `MISE_GO_SET_GOBIN=false` | same, as Windows paths |
| Tool versions | `mise/config.toml` via `MISE_CONFIG_DIR` | same file via `MISE_CONFIG_DIR` |
| Prompt | `oh-my-posh init zsh` | `oh-my-posh init pwsh` |
| Plugin model | `zsh/plugins/*.zsh` auto-sourced | single `profile.ps1`; no plugin directory |

---

## Plugins vs Scripts

- `zsh/plugins/*.zsh` — sourced automatically, in filename order, by the loop in `zsh/init.zsh`. Add a file here and it loads in every shell; no registration step.
- `zsh/scripts/*.zsh` — not auto-loaded. `zsh/scripts/clip.zsh` is sourced explicitly by `zsh/init.zsh`; `els`, `els-cli`, and `els-env` are reached through aliases in `zsh/alias.zsh`.
- `zsh/completions/` — added to `fpath` by `zsh/init.zsh`, so `compinit` picks the files up.

---

## Coding Standards & Conventions

- 2-space indentation, LF endings, UTF-8, final newline, no trailing whitespace (`.editorconfig`).
- Shell functions are named `<domain>_<verb>` (`ssh_agent_is_valid`, `start_named_ssh_agent`, `supabase_profile_use`); public entry points are thin aliases at the end of the file.
- Every function-local variable is declared with `local`; zsh-specific modifiers (`${file:t:r}`) are preferred over spawning `basename`.
- Re-sourced files must be idempotent: guard `PATH` with `typeset -U path` instead of appending blindly.
- Interactive prompts use `gum` when available and fall back to `read`; never assume `gum`.
- Side-effecting commands must degrade safely in non-interactive shells (see the `[[ -o interactive ]]` / `[[ -t 0 ]]` guards in `ssh.zsh`).
- Scripts depending on a tool verify it first (`command -v`) or document the requirement in `docs/`.

---

## Gotchas & Non-Obvious Patterns

1. **Two SSH state locations.** Agents are recorded as env files under `~/.cache/ssh-agents/`; private keys live under `~/.ssh/<provider>/<account>/key`. The env file holds only `SSH_AGENT_PID` and `SSH_AUTH_SOCK`.
2. **`ssh-agent-load` prompts twice; `load_named_ssh_agent` does not.** The alias routes through `load_current_ssh_agent`, which asks for an agent and then a key. The underlying loader stays silent, which is what scripts should call.
3. **A foreign agent socket is ignored.** `~/.ssh/agent/s.*` exists on this machine, but `ssh_agent_is_valid` requires `SSH_AGENT_PID`, so the plugin neither lists nor reuses that agent.
4. **Key discovery is validated, not pattern-matched.** Anything under `~/.ssh` that `ssh-keygen -l -f` accepts is offered — including passphrase-protected keys and a legacy `github/work/old/1/key`; `*.pub`, `config`, `known_hosts*`, and `agent/` are skipped.
5. **`typeset -U path`** before prepending `~/go/bin` keeps re-sourcing from stacking duplicates; replacing it with a plain `path=(...)` would silently reintroduce duplicates.
6. **`cygpath` needs targeted fixes.** `CONFIG_ROOT` is converted once in `zsh/init.zsh`, and `__zoxide_pwd` is overridden because zoxide passes the literal string `\builtin pwd -L` to `cygpath` instead of executing it.
7. **`MISE_GO_SET_GOBIN=false` in both shells.** Without it, mise's Go plugin rewrites `GOBIN` to the active Go version's bin directory on every prompt.
8. **WezTerm launches `bash.exe -c zsh`** (`wezterm/init.lua`), so the zsh startup path always runs; `WEZTERM_EXE_DIR` is prepended to `PATH` so `wezterm` resolves to the nightly or installed build actually in use.
9. **The alias block is the public API.** Changing an alias in `zsh/plugins/*.zsh` or `zsh/alias.zsh` requires the matching update in `docs/`; `docs/ssh.md` names the alias block explicitly for that reason.
10. **Docs describe reality, not intent.** Undocumented subsystems are listed as `— (planned)` in `docs/index.md` rather than linked to pages that do not exist.
11. **`PowerShellEditorServices.json` is runtime state, not config.** It is generated by PSES (pipe names, PS version), untracked, and gitignored; safe to delete.
